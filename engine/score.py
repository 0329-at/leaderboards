"""Turns readings into one result. Lower is better everywhere.

Every reading is logged and divided by what counts as a full win for it, so all six
stats share one scale: 1.0 means "a full win apart". The leads are averaged. One big lead
beats several tiny ones: 5 times faster is 0.77 of a full win, 1.1 times slower costs 0.05.
web/src/lib/score.ts is the same formula. A test compares them.
"""
from __future__ import annotations
import math
import statistics

DRAW = 0.01      # an average lead under this shows as 50 to 50, so it is a draw
BAND = 0.01      # sure() wants more than this. For an 8 times full win that is 2%
MIN_ROUNDS = 8   # and at least this many paired rounds
BIG = 1 / 3       # this share of the fights in each stat ends in a big win. It only picks the show


def load(values, parts):
    """parts: (weight, full win) for every value. Weights add up to 1."""
    return sum(weight * math.log(value) / math.log(full) for value, (weight, full) in zip(values, parts, strict=True))


def interval(numbers):
    """Where the median is, with at least 95% confidence. Counting ranks needs no assumptions and no dice."""
    n, tail, skip = len(numbers), 0.0, 0
    while (tail := tail + math.comb(n, skip) / 2**n) <= .025:
        skip += 1
    ordered = sorted(numbers)
    return ordered[max(skip - 1, 0)], ordered[n - max(skip, 1)]


def verdict(a, b):
    """a, b or = from two median loads. The better number wins, however small the gap. Only equal ones, or one nobody measured, are nobody's."""
    if a is None or b is None or a == b:
        return "="
    return "a" if a < b else "b"


def sure(a, b):
    """Whether a would very likely win again: paired rounds of loads, and the whole interval has to clear the band. Only the results page asks."""
    return len(a) == len(b) >= MIN_ROUNDS and interval([x - y for x, y in zip(a, b)])[1] < -BAND


def match(a, b, calls):
    """One bout from two rows of six loads and the six calls. Scores add up to 100."""
    leads = [0.0 if c == "=" else max(-1.0, min(1.0, y - x)) for x, y, c in zip(a, b, calls, strict=True)]
    mean = sum(leads) / len(leads)
    return {"score": 50 + 50 * mean, "winner": None if abs(mean) < DRAW else 0 if mean > 0 else 1}


def cutoff(gaps, fights):
    """How far apart two loads must be for a big win: the widest third of all fights in that stat.

    When most fights have no winner, no more than half of the wins are big. None means nobody won."""
    count = min(round(fights * BIG), math.ceil(len(gaps) / 2))
    return sorted(gaps, reverse=True)[count - 1] if count else None


def ladder(loads, langs, call):
    """One place per language, held by its best skin.

    A skin's score is its average match score against every other language, where each language
    counts once however many skins it has. The record is best skin against best skin."""
    teams = {}
    for ident in loads:
        teams.setdefault(langs[ident], []).append(ident)
    fight = lambda a, b: match(loads[a], loads[b], call(a, b))
    scores = {a: statistics.fmean(statistics.fmean(fight(a, b)["score"] for b in team) for lang, team in teams.items() if lang != langs[a])
              for a in loads} if len(teams) > 1 else {}
    best = {lang: min(team, key=lambda k: (-scores[k], k)) for lang, team in teams.items()} if scores else {}
    rows = []
    for lang, ident in best.items():
        winners = [fight(ident, rival)["winner"] for other, rival in best.items() if other != lang]
        rows.append({"id": lang, "skin": ident, "score": round(scores[ident], 1), "wins": winners.count(0), "losses": winners.count(1), "draws": winners.count(None)})
    return sorted(rows, key=lambda r: (-scores[r["skin"]], r["id"])), {k: round(v, 1) for k, v in scores.items()}
