"""Writes the game page, the results page and the ladder in the README. The numbers go in here, web/ shows them."""
from __future__ import annotations
from hashlib import sha256
from html import escape
import json
import shutil

from engine import bench, report, roster

DOCS = bench.SEASON.parent.parent
FONTS = ("chakra-petch-latin-500-normal", "saira-latin-wght-italic")


def stamp(name):
    """The file's own hash in its address, so nobody keeps an old copy. A star stands for all files like it, and they share one."""
    files = sorted((DOCS / "assets").glob(name))
    if not files:
        raise FileNotFoundError(f"docs/assets/{name} is missing. Run pnpm build in web/.")
    return f"assets/{name}?v={sha256(b''.join(f.read_bytes() for f in files)).hexdigest()[:10]}"


def plain(data):
    """The ladder for anyone without JavaScript."""
    skins = {s["id"]: (f["name"], s) for f in data["fighters"] for s in f["skins"]}
    head = "".join(f"<th>{escape(roster.WORDS['axis.' + a['id']])}</th>" for a in data["axes"])
    rows = "".join(f"<tr><td>{n}</td><td>{escape(skins[r['skin']][0])}</td><td>{r['score']}</td>"
                   + "".join(f"<td>{escape(roster.headline(a['id'], p))}</td>" for p, a in zip(skins[r["skin"]][1]["parts"], data["axes"])) + "</tr>"
                   for n, r in enumerate(data["ladder"], 1))
    return f"<h1>The ladder</h1><p>The arena needs JavaScript. The results do not.</p><table><tr><th>#</th><th>Language</th><th>Score</th>{head}</tr>{rows}</table>"


def build(season):
    data = roster.data(season)
    blob = json.dumps(data, separators=(",", ":"), ensure_ascii=False).replace("<", "\\u003c")
    held = sum(h is not None for h in data["holders"])
    fonts = "\n".join(f'<link rel="preload" href="assets/{f}.woff2" as="font" type="font/woff2" crossorigin>' for f in FONTS)
    css = stamp("app.css")
    return f"""<!doctype html>
<html lang="en" data-stage="0">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>CompilerBench | The programming language arena</title>
<meta name="description" content="{len(data['ladder'])} languages, six rounds, {held} belts taken. Pick your fighter.">
<style>html{{background:#25232d;color-scheme:dark}}</style>
<link rel="preload" href="{css}" as="style">
{fonts}
<script defer src="{stamp('app.js')}" data-ring="{stamp('ring.js')}" data-sound="{stamp('sound.js')}" data-words="{stamp('words/*.js')}"></script>
<script>{(DOCS / "assets/early.js").read_text().strip()}</script>
</head>
<body>
<div id="app"><noscript>{plain(data)}</noscript></div>
<link rel="stylesheet" href="{css}">
<script type="application/json" id="arena-data">{blob}</script>
</body>
</html>
"""


def readme(season):
    path = bench.ROOT / "README.md"
    text = path.read_text()
    start, end = "<!-- LADDER: START -->\n", "<!-- LADDER: END -->"
    at, to = text.index(start) + len(start), text.index(end)
    host = season["machine"]
    where = f"[Public CI run]({host['ci_run']})" if host["ci_run"] else "Fought on a contributor's own computer, not CI"
    note = f"{where}: {host['cpu']}, {host['system']}, {season['rounds']} rounds, {season['finished'][:10]}."
    board = f"{roster.table(season)}\n\n{note}" if season["rounds"] else "No season yet. The ladder is empty and every belt is up for grabs."
    return path, f"{text[:at]}{board}\n{text[to:]}"


def preview(path, to=bench.ROOT / ".work" / "local"):
    """The whole site with the numbers from one file, in a folder git ignores. Nothing in docs/ changes."""
    season = json.loads(path.read_text())
    pages = {"index.html": build(season), "results/index.html": report.build(season)}
    for folder in ("assets", "audio"):
        shutil.copytree(DOCS / folder, to / folder, dirs_exist_ok=True)
    for name, text in pages.items():
        (to / name).parent.mkdir(parents=True, exist_ok=True)
        (to / name).write_text(text)
    print(f"Open {to / 'index.html'}")
    return 0


def render(check=False):
    season = roster.published()
    stale = [(path, text) for path, text in ((DOCS / "index.html", build(season)), (DOCS / "results/index.html", report.build(season)), readme(season))
             if not path.exists() or path.read_text() != text]
    for path, text in stale:
        name = path.relative_to(bench.ROOT)
        if check:
            print(f"{name} is out of date. Run python3 arena.py render.")
        else:
            path.parent.mkdir(exist_ok=True)
            path.write_text(text)
            print(f"Wrote {name}.")
    if not stale:
        print("The pages and the README are up to date.")
    return int(check and bool(stale))
