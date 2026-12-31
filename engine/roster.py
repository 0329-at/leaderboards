"""What the page knows: who is in, what the season measured, and who holds which belt."""
from __future__ import annotations
from colorsys import hls_to_rgb
from hashlib import sha256
from itertools import combinations
import json
import math
from pathlib import Path
import statistics

from engine import bench, code, look, score

REPO = "https://github.com/CompilerBench/leaderboards"
JOIN = f"{REPO}/blob/main/CONTRIBUTING.md"
MIB = 2**20
# Six stats, one belt each. Every stat is made of parts that weigh the same: name, unit, and how
# many times better counts as a full win. A full win is set once per season and never per language.
AXES = {
    "expressiveness": (("size", "tokens", 2), ("boilerplate", "x", 1.25), ("change", "tokens", 2)),
    "dev-loop": (("warm", "ms", 8), ("cold", "ms", 8)),
    "startup": (("time", "ms", 8), ("memory", "MiB", 8)),
    "peak": tuple((group.lower().replace(" ", "-"), "ms", 8) for group in bench.GROUPS),
    "memory": tuple((group.lower().replace(" ", "-"), "MiB", 8) for group in bench.GROUPS),
    "disk": (("deploy", "MiB", 16), ("development", "MiB", 16)),
}
LEAST_MIB = 1  # below this, the reading is about page sizes and not about the language
WORDS = json.loads((bench.ROOT / "web/src/words/english.json").read_text())


mean = statistics.geometric_mean
median = statistics.median


def trouble(season):
    """Every failed round, in words."""
    return [f"{ident}: {why}" for ident, why in season["absent"].items()] + \
           [f"{r['fighter']}, round {r['round'] + 1}: {r['error']}" for r in season["runs"] if "error" in r]


def spare(peak, start):
    """Memory a job needs on top of a running program."""
    return max((peak - start) / MIB, LEAST_MIB)


def rounds(season, ident, lang):
    """Six lists for one fighter, with the parts of that stat for every round."""
    source, info = season["code"][lang], season["fighters"][ident]
    size = [source["tokens"], source["stripped"] / source["gzip"], sum(source["changes"].values())]
    disk = [(info["disk"][0] + info["disk"][1]) / MIB, info["disk"][2] / MIB] if info["disk"] else None
    out = [[] for _ in AXES]
    for run in (r for r in season["runs"] if r["fighter"] == ident):
        start, held = (median(s[n] for s in run["startup"]) for n in (0, 1))
        jobs = run["jobs"]
        parts = (size, [run["warm"] / 1e6, run["cold"] / 1e6], [start / 1e6, held / MIB],
                 [mean(jobs[j][0] / 1e6 for j in group) for group in bench.GROUPS.values()],
                 [mean(spare(jobs[j][1], held) for j in group) for group in bench.GROUPS.values()], disk)
        for row, given in zip(out, parts):
            row.append(given)
    return out


def scales():
    return [[(1 / len(parts), full) for _, _, full in parts] for parts in AXES.values()]


def results(season):
    """Medians, loads, the call for every pair and stat, and who beats everybody else in each stat.

    One failure and a fighter has no numbers at all. A stat that was not measured belongs to nobody."""
    langs = {k: v["lang"] for k, v in bench.load().items()}
    failed = {r["fighter"] for r in season["runs"] if "error" in r}
    parts, loads, paired = {}, {}, {}
    for ident in season["fighters"]:
        if ident in failed:
            continue
        rows = rounds(season, ident, langs[ident])
        parts[ident] = [[round(median(column), 3) for column in zip(*row)] if row[0] else None for row in rows]
        loads[ident] = [round(score.load(p, s), 4) if p else None for p, s in zip(parts[ident], scales())]
        paired[ident] = [[score.load(p, s) for p in row] if row[0] else [] for row, s in zip(rows, scales())]
    calls = {(a, b): "".join(score.verdict(paired[a][i], paired[b][i]) for i in range(len(AXES))) for a, b in combinations(parts, 2)}
    flip = {"a": "b", "b": "a", "=": "="}
    call = lambda a, b: calls[a, b] if (a, b) in calls else "".join(flip[c] for c in calls[b, a])
    flat = {k: [v or 0 for v in row] for k, row in loads.items()}  # never read: an unmeasured stat is always "="
    holders = []
    for i in range(len(AXES)):
        champions = [a for a in parts if (others := [b for b in parts if langs[b] != langs[a]]) and all(call(a, b)[i] == "a" for b in others)]
        holders.append(min(champions, key=lambda k: (loads[k][i], k), default=None))
    ranks, scores = score.ladder(flat, langs, call)
    # What counts as a big win is read off the season itself, stat by stat.
    fights = [(a, b) for a, b in calls if langs[a] != langs[b]]
    big = [score.cutoff([abs(loads[a][i] - loads[b][i]) for a, b in fights if calls[a, b][i] != "="], len(fights)) for i in range(len(AXES))]
    return {"parts": parts, "loads": loads, "calls": calls, "call": call, "holders": holders, "ladder": ranks, "scores": scores, "big": big}


def bonus(season, fighters):
    """The most memory from a clean copy to passing tests. Three readings each, so a champion's worst has to beat everybody's best."""
    cards = bench.load()
    held = {k: [m / MIB for m in season["fighters"][k]["cold_memory"]] for k in fighters}
    holder = next((a for a in held if any(cards[b]["lang"] != cards[a]["lang"] for b in held)
                   and all(max(held[a]) < min(held[b]) for b in held if cards[b]["lang"] != cards[a]["lang"])), None)
    return {"holder": holder, "values": {k: round(median(v), 1) for k, v in held.items()}}


def details(season, ident):
    """Numbers for a language's own page. None of them score."""
    info, runs = season["fighters"][ident], [r for r in season["runs"] if r["fighter"] == ident]
    held = median(s[1] for r in runs for s in r["startup"])
    jobs = {}
    for job in bench.JOBS:
        rows = [r["jobs"][job] for r in runs]
        jobs[job] = [round(median(r[0] for r in rows) / 1e6, 3), round(spare(median(r[1] for r in rows), held), 1), round(median(r[5][0] for r in rows) / 1e6, 3)]
    release = info["release"]
    return {"jobs": jobs, "still": round(median(r["still"] for r in runs) / 1e6, 1),
            "release": [round(median(r[0] for r in release) / 1e6), round(median(r[1] for r in release) / MIB)] if release else None,
            "cores": round(sum(j[2] for r in runs for j in r["jobs"].values()) / sum(j[3] for r in runs for j in r["jobs"].values()), 2),
            "disk": [round(d / MIB, 1) for d in info["disk"]] if info["disk"] else None, "packages": info["packages"]}


def shade(ident):
    """A stable colour for a fighter that has not picked one."""
    return "#" + "".join(f"{round(c * 255):02x}" for c in hls_to_rgb(sha256(ident.encode()).digest()[0] % 24 / 24, .62, .55))


def data(season):
    """Everything web/ needs. Its shape is RawData in web/src/lib/types.ts."""
    found, cards = results(season), bench.load()
    ranked = {row["id"]: n for n, row in enumerate(found["ladder"])}
    langs = {}
    for ident, card in cards.items():
        langs.setdefault(card["lang"], []).append(ident)
    fighters, looks = [], look.load()
    for lang in sorted(langs, key=lambda k: (ranked.get(k, len(ranked)), k)):
        card = cards[langs[lang][0]]
        its = looks[lang]
        skins = []
        for ident in sorted(langs[lang], key=lambda k: (-found["scores"].get(k, -1), k)):
            skin = {"id": ident, "name": cards[ident]["skin"], "how": cards[ident]["how"], **its["skins"].get(cards[ident]["kit"], {})}
            if ident in found["parts"]:
                skin |= {"version": season["fighters"][ident]["version"], "score": found["scores"].get(ident, 50), "loads": found["loads"][ident],
                         "parts": found["parts"][ident], "more": details(season, ident)}
            skins.append(skin)
        fighter = {"id": lang, "name": card["name"], "url": card["url"], "code": f"{REPO}/tree/main/fighters/{lang}",
                   "color": its["color"] or shade(lang), **its["moves"], "skins": skins}
        if its["show"]:
            fighter["show"] = its["show"]
        if its["logo"]:
            fighter["logo"] = its["logo"]
        if lang in season["code"]:
            fighter["source"] = {key: season["code"][lang][key] for key in ("tokens", "lines", "bytes", "gzip", "changes")}
        fighters.append(fighter)
    # A rival may be on its way still. Those lines wait.
    rivals = {pair: sides for its in looks.values() for pair, sides in its["rivals"].items() if set(sides) <= {f["id"] for f in fighters}}
    real = [skin["id"] for f in fighters for skin in f["skins"] if "loads" in skin]
    return {"fighters": fighters, "axes": [{"id": k, "parts": [{"id": p[0], "unit": p[1], "full": p[2]} for p in parts]} for k, parts in AXES.items()],
            "groups": {group.lower().replace(" ", "-"): jobs for group, jobs in bench.GROUPS.items()}, "chores": bench.CHORES,
            "effects": {key: look.EFFECTS[key] for key in ("combos", "shapes")}, "big": found["big"],
            "show": {key: look.SHOWTIME[key] for key in (*look.STYLES.values(), "anyone")} | {"balloons": look.BALLOONS, "rivals": rivals},
            "real": real, "verdicts": "".join(found["call"](a, b) for a, b in combinations(real, 2)), "holders": found["holders"],
            "bonus": bonus(season, real), "ladder": found["ladder"], "draw": score.DRAW,
            "season": {"rounds": season["rounds"], "date": season["finished"][:10], **season["machine"]}, "join": JOIN}


def shown(value, unit):
    if unit == "x":
        return f"{value:.2f}×"
    if unit == "tokens":
        return f"{value:,.0f}"
    if unit == "ms" and value >= 1000:
        return f"{value / 1000:.1f} s"
    return f"{value:.{0 if value >= 100 else 1 if value >= 1 else 2}f} {unit}"


def headline(axis, parts):
    """One number for a table cell: the average of like with like, otherwise the first part."""
    kinds = AXES[axis]
    if parts is None:
        return "–"
    return shown(mean(parts) if len({unit for _, unit, _ in kinds}) == 1 else parts[0], kinds[0][1])


def published():
    """The season in docs/data, or an empty one. Without a season everybody is listed with no numbers."""
    if bench.SEASON.exists():
        return json.loads(bench.SEASON.read_text())
    return {"machine": {"system": "", "arch": "", "cpu": "", "cpus": 0, "ci_run": None, "image": None}, "rounds": 0, "absent": {}, "order": [],
            "code": {}, "fighters": {}, "runs": [], "started": "", "finished": ""}


def table(season):
    """The ladder as Markdown, for the README and the terminal."""
    found, cards = results(season), bench.load()
    lines = ["| # | Language | Score | W-L-D | " + " | ".join(WORDS[f"axis.{a}"] for a in AXES) + " |", "|--:|---|--:|---|" + "--:|" * len(AXES)]
    for n, row in enumerate(found["ladder"], 1):
        skin = row["skin"]
        cells = [headline(axis, parts) for axis, parts in zip(AXES, found["parts"][skin])]
        cells = [f"**{cell}**" if found["holders"][i] == skin else cell for i, cell in enumerate(cells)]
        name = cards[skin]["name"] + (f" ({cards[skin]['skin']})" if sum(c["lang"] == row["id"] for c in cards.values()) > 1 else "")
        lines.append(f"| {n} | {name} | {row['score']} | {row['wins']}-{row['losses']}-{row['draws']} | " + " | ".join(cells) + " |")
    return "\n".join(lines)
