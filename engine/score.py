"""Turns readings into one result. Lower is better everywhere.

In every stat two fighters split 100 points: whoever needs half as much gets 67, the other 33.
A fight's score is the average of the six. One of them is time that a person sits through again
and again: the dev loop. There, twice as long hurts more when it is a minute than when it is a
second, so that round counts for more the longer the slower one takes. What is long is read off
the field: it is the average dev loop of all languages. Nobody has to pick a number.
web/src/lib/score.ts is the same formula. A test compares them.
"""
from __future__ import annotations
import math
import statistics

EVEN = 50        # what each side gets when both are the same
DRAW = 0.5       # closer to 50 than this shows as 50 to 50, so it is a draw
BAND = 0.02      # sure() wants more than this: 2% better
MIN_ROUNDS = 8   # and at least this many paired rounds
BIG = 1 / 3      # this share of all rounds is a big win, and of all fights a knockout. Both only pick the show


def load(values):
    """One stat of one fighter: the logarithm of the geometric mean of its parts. A difference of two loads is how many times apart they are."""
    return statistics.fmean(math.log(v) for v in values)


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


def points(a, b):
    """What a gets out of 100 in one stat: in proportion, so b / (a + b) with the numbers themselves."""
    return EVEN if a is None or b is None else 100 / (1 + math.exp(a - b))


def patience(loads, langs, axis):
    """The usual wait: the average over all languages of what each needs with its quickest skin. None if nobody was measured."""
    quickest = {}
    for ident, row in loads.items():
        if row[axis] is not None:
            quickest[langs[ident]] = min(row[axis], quickest.get(langs[ident], math.inf))
    return {"axis": axis, "usual": round(statistics.fmean(math.exp(v) for v in quickest.values()), 3)} if quickest else None


def weights(a, b, wait):
    """How much each round counts. All of them 1, except the one with the wait: next to nothing on top for a short one, and in step with the time for a long one."""
    out = [1.0] * len(a)
    if wait and None not in (slow := (a[wait["axis"]], b[wait["axis"]])):
        out[wait["axis"]] = math.hypot(1, math.exp(max(slow)) / wait["usual"])
    return out


def match(a, b, wait=None):
    """One bout from two rows of six loads. Scores add up to 100. `wait` comes from patience()."""
    score = statistics.fmean([points(x, y) for x, y in zip(a, b, strict=True)], weights(a, b, wait))
    return {"score": score, "winner": None if abs(score - EVEN) < DRAW else 0 if score > EVEN else 1}


def cutoff(shares, count):
    """The split from which a result is among the widest third of `count` results. Shares are the winners' points out of 100.

    When most of them had no winner, no more than half of the wins get in. None means nobody won."""
    most = min(round(count * BIG), math.ceil(len(shares) / 2))
    return math.floor(sorted(shares, reverse=True)[most - 1] * 1000) / 1000 if most else None


def ladder(loads, langs, wait=None):
    """One place per language, held by its best skin.

    A skin's score is its average match score against every other language, where each language
    counts once however many skins it has. The record is best skin against best skin."""
    teams = {}
    for ident in loads:
        teams.setdefault(langs[ident], []).append(ident)
    fight = lambda a, b: match(loads[a], loads[b], wait)
    scores = {a: statistics.fmean(statistics.fmean(fight(a, b)["score"] for b in team) for lang, team in teams.items() if lang != langs[a])
              for a in loads} if len(teams) > 1 else {}
    best = {lang: min(team, key=lambda k: (-scores[k], k)) for lang, team in teams.items()} if scores else {}
    rows = []
    for lang, ident in best.items():
        winners = [fight(ident, rival)["winner"] for other, rival in best.items() if other != lang]
        rows.append({"id": lang, "skin": ident, "score": round(scores[ident], 1), "wins": winners.count(0), "losses": winners.count(1), "draws": winners.count(None)})
    return sorted(rows, key=lambda r: (-scores[r["skin"]], r["id"])), {k: round(v, 1) for k, v in scores.items()}
