"""Puts the numbers of the languages together. The page shows, for each one, the newest numbers that still fit the checkout.

Languages never share a machine, so a new one can be measured alone and join the numbers that are there.
Nothing in this file touches a reading, and changing it makes no numbers invalid.
"""
import copy
from functools import lru_cache
import re
import statistics

from engine import bench, code
from engine.bench import need

FILE = bench.ROOT / "docs/data/numbers.json"
LEAST = 15  # rounds before numbers go on the page
YARDSTICK = ("arithmetic", "memory")
# How far a machine may be from the others in arithmetic. Machines of one kind are within 0.1%. Memory is only
# reported: it goes up and down by half on one machine from round to round, so it says nothing about the machine.
APART = 0.05


def rules():
    return {name: bench.digest(bench.ROOT / name) for name in bench.RULES}


@lru_cache
def counted(lang):
    """The size of its source. gzip comes in versions that pack a little differently, so it is no proof."""
    return {k: v for k, v in code.measure(bench.HOME / lang).items() if k != "gzip"}


def recounted(lang, was):
    return counted(lang) == {k: v for k, v in was.items() if k != "gzip"}


def together(parts, rounds):
    """The card of several languages. Inside a language the order was shuffled as always."""
    halves = [bench.order(part["fighters"], rounds) for _, part in sorted(parts.items())]
    return [[ident for half in halves for ident in half[n]] for n in range(rounds)]


def split(data):
    """{language: the file it had when it was measured alone}."""
    roster, out = bench.load(), {}
    if "parts" not in data:
        langs = {*data["code"], *(roster[i]["lang"] for i in data["absent"] if i in roster)}
        need(len(langs) == 1, "each file has to hold one language, or numbers that were joined before")
        return {langs.pop(): data}
    for lang, part in data["parts"].items():
        mine = set(part["fighters"])
        one = {k: v for k, v in data.items() if k != "parts"}
        out[lang] = {**one, "machine": {**data["machine"], "ci_run": part["ci_run"]}, "started": part["started"], "finished": part["finished"], "yardstick": part["yardstick"],
                     "code": {lang: data["code"][lang]}, "fighters": {i: data["fighters"][i] for i in part["fighters"]},
                     "absent": {i: why for i, why in data["absent"].items() if i in roster and roster[i]["lang"] == lang},
                     "order": bench.order(mine, data["rounds"]), "runs": [r for r in data["runs"] if r["fighter"] in mine]}
    return out


def unfit(lang, one):
    """Why these numbers don't belong to this checkout, or nothing."""
    roster = bench.load()
    skins = {i for i, card in roster.items() if card["lang"] == lang}
    if one.get("schema") != 2 or one["rules"] != rules():
        return "measured with other rules"
    if not skins:
        return "no longer in fighters/"
    if not one["fighters"]:
        return "could not fight: " + "; ".join(one["absent"].values())
    if {*one["fighters"], *one["absent"]} != skins:
        return "its list of skins changed"
    if any(info["pins"] != bench.pins(roster[i]) for i, info in one["fighters"].items()):
        return "its source or commands changed"
    if not recounted(lang, one["code"][lang]):
        return "its source is counted differently now"


def lost(one):
    """What went wrong in these numbers. Such a language is measured again."""
    if one["absent"] or any("error" in run for run in one["runs"]):
        return "not every round went well"


def alike(one):
    """What has to be the same before two machines can be compared. A point release of the system outside the container doesn't matter."""
    host = one["machine"]
    return {"rounds": one["rounds"], "answers": one["answers"], **{k: host[k] for k in ("cpu", "cpus", "arch", "image")}, "system": re.sub(r"(\d+\.\d+)\.\d+", r"\1", host["system"])}


def strides(parts):
    """{language: how much slower its machine did the yardstick than the middle one, per kind of work}."""
    each = {lang: [statistics.median(kind) for kind in zip(*part["yardstick"], strict=True)] for lang, part in parts.items()}
    middle = [statistics.median(kind) for kind in zip(*each.values(), strict=True)]
    return {lang: [mine / usual - 1 for mine, usual in zip(own, middle)] for lang, own in each.items()}


def misfit(parts):
    """{language: why its machine can't be compared}."""
    return {lang: f"its machine did the yardstick {abs(off):.0%} {'slower' if off > 0 else 'faster'} than the others" for lang, (off, _) in strides(parts).items() if abs(off) > APART}


def merge(new, old=(), log=print):
    """Every new file has to fit. The old ones, newest numbers first, fill in the other languages where they still fit."""
    fresh, kept = {}, {}
    for data in new:
        for lang, one in split(data).items():
            need(lang not in fresh, f"{lang} is in there twice")
            fresh[lang] = one
    for data in sorted(old, key=lambda d: d.get("finished") or "", reverse=True):
        if data.get("schema") != 2 or data["rules"] != rules():
            log("Left out numbers measured with other rules.")
            continue
        for lang, one in split(data).items():
            if (why := unfit(lang, one) or lost(one)):
                log(f"Left out numbers of {lang}: {why}.")
            else:
                kept.setdefault(lang, []).append(one)
    need(fresh or kept, "nothing to merge")
    # The kind of machine that most languages have numbers from. Between two, the newer one.
    kinds = []
    for one in (one for ones in kept.values() for one in ones):
        if alike(one) not in kinds:
            kinds.append(alike(one))
    def weight(kind):
        ours = [one["finished"] for ones in kept.values() for one in ones if alike(one) == kind]
        return sum(any(alike(one) == kind for one in ones) for ones in kept.values()), max(ours)
    kind = max(kinds, key=weight) if kinds else alike(next(iter(fresh.values())))
    for lang, one in fresh.items():
        need(not (why := unfit(lang, one)), f"{lang}: {why}")
        for key, value in alike(one).items():
            shown = "" if key == "answers" else f" is {value}, not {kind[key]}"
            need(value == kind[key], f"{lang} ran on another machine or by other rules: {key}{shown}. Run it again")
    # Newest first by when the language itself was measured, not by when it was put together with others.
    chosen = {lang: max(fits, key=lambda one: one["finished"]) for lang, ones in kept.items() if (fits := [one for one in ones if alike(one) == kind])} | fresh
    parts = {lang: {"fighters": sorted(one["fighters"]), "started": one["started"], "finished": one["finished"], "ci_run": one["machine"]["ci_run"], "yardstick": one["yardstick"]}
             for lang, one in sorted(chosen.items())}
    for lang, why in misfit(parts).items():
        need(lang not in fresh, f"{lang}: {why}. Run it again")
        log(f"Left out numbers of {lang}: {why}.")
        del parts[lang], chosen[lang]
    last = max(chosen.values(), key=lambda one: one["finished"])
    links = [part["ci_run"] for part in parts.values()]
    data = copy.deepcopy({k: v for k, v in last.items() if k != "yardstick"})
    data |= {"machine": {**last["machine"], "ci_run": last["machine"]["ci_run"] if all(links) else None}, "parts": parts, "order": together(parts, last["rounds"]),
             "started": min(p["started"] for p in parts.values()), "finished": last["finished"]}
    for key in ("absent", "code", "fighters"):
        data[key] = dict(sorted((k, v) for one in chosen.values() for k, v in one[key].items()))
    runs = {(r["round"], r["fighter"]): r for one in chosen.values() for r in one["runs"]}
    need(len(runs) == sum(len(one["runs"]) for one in chosen.values()), "some rounds are in there twice")
    data["runs"] = [runs[n, ident] for n, card in enumerate(data["order"]) for ident in card]
    return data


def show(old, page, log=print):
    """What the public page gets. It stays as it is until there are new numbers for all of its languages, so nobody disappears while they are measured."""
    try:
        joined = merge([], old, log)
    except ValueError as problem:
        log(f"No numbers fit: {problem}.")
        joined = None
    if page:
        roster = bench.load()
        still = {roster[i]["lang"] for i in page["fighters"] if i in roster}
        waiting = sorted(still - set(joined["parts"] if joined else ()))
        if waiting:
            need(all(i in roster for i in page["fighters"]), "the page has a fighter that is gone, and the new numbers aren't complete")
            log(f"The page stays as it is. Waiting for {', '.join(waiting)}.")
            return page
    need(joined, "there is nothing to show")
    if missing := sorted({card["lang"] for card in bench.load().values()} - set(joined["parts"])):
        log(f"No numbers yet for {', '.join(missing)}.")
    verify(joined)
    return joined


def due(old, log=print):
    """The languages without numbers that fit."""
    langs = sorted({card["lang"] for card in bench.load().values()})
    try:
        there = merge([], old, log)["parts"]
    except ValueError:
        there = {}
    return [lang for lang in langs if lang not in there]


def verify(data):
    """Work out every answer again and refuse numbers that don't match this checkout."""
    need(data.get("schema") == 2, "these numbers are from older rules. Measure again")
    need(data["rules"] == rules(), "these numbers were measured with other rules. Measure again")
    roster = bench.load()
    parts = data.get("parts")
    if parts:
        need(sorted(i for p in parts.values() for i in p["fighters"]) == sorted(data["fighters"]), "the parts don't add up")
        need(not (odd := misfit(parts)), "; ".join(f"{lang}: {why}" for lang, why in odd.items()))
    sticks = [part["yardstick"] for part in parts.values()] if parts else [data["yardstick"]]
    need(all(len(rows) == data["rounds"] and all(len(row) == len(YARDSTICK) and min(row) > 0 for row in rows) for rows in sticks), "yardsticks are missing")
    need(data["order"] == (together(parts, data["rounds"]) if parts else bench.order(data["fighters"], data["rounds"])), "the order of play was changed")
    for ident, info in data["fighters"].items():
        need(ident in roster, f"{ident}: no such fighter")
        need(info["pins"] == bench.pins(roster[ident]), f"{ident}: its source or commands changed since it was measured. Measure it again")
    for lang, was in data["code"].items():
        need(recounted(lang, was), f"{lang}: its source is counted differently now. Measure it again")
    need([(r["round"], r["fighter"]) for r in data["runs"]] == [(n, i) for n, card in enumerate(data["order"]) for i in card], "runs are missing or out of order")
    for run in data["runs"]:
        if "error" in run:
            continue
        need(set(run["jobs"]) == set(bench.JOBS), f"{run['fighter']}: jobs are missing in round {run['round']}")
        need(len(run["loop"]) == bench.LOOPS, f"{run['fighter']}: dev loops are missing in round {run['round']}")
        numbers = [*run["loop"], run["still"], *(n for s in run["startup"] for n in s), *(n for j in run["jobs"].values() for n in j[:5])]
        need(all(isinstance(n, int) and n > 0 for n in numbers), f"{run['fighter']}: empty reading in round {run['round']}")
    known = bench.answers()
    need(data["answers"] == {job: [known[q] for q in bench.full(job)] for job in bench.JOBS}, "the published answers are wrong")
    return len(known)
