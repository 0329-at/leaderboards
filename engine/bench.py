"""Clocks every skin of every fighter on the same jobs, in the same session, one after another.

Twenty jobs are timed and four chores only have to be right. A program reads one question per
line and answers it before it gets the next one, so the clock stands outside and nobody can
work ahead. Every round does this for every skin, in a new order:
  cold     a clean copy, one edited number, build, and all 20 jobs right on tiny questions
  warm     another edited number, the same command, with whatever the first run left behind
  still    the same command again with nothing changed
  startup  five fresh programs, each answering one tiny question
  jobs     one fresh program per job, asked for at least a second
The arena supplies the questions and checks every answer. A fighter supplies only code.
"""
from __future__ import annotations
import datetime as dt
import hashlib
import json
from multiprocessing import Pool
import os
from pathlib import Path
import platform
import random
import re
import shlex
import shutil
import statistics
import tempfile

from engine import code, oracle, place

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "fighters"
SEASON = ROOT / "docs/data/season.json"
RULES = ("engine/bench.py", "engine/place.py", "engine/clock.c", "engine/oracle.py", "engine/code.py")
GROUPS = {
    "Numbers": ("mix", "nbody", "matrix", "sieve"),
    "Data": ("sort", "words", "route", "life"),
    "Objects": ("trees", "shapes", "lru", "snapshots"),
    "Text and tools": ("parse", "vm", "markdown", "squeeze"),
    "Library": ("regex", "bigint", "json", "digest"),
}
JOBS = [job for group in GROUPS.values() for job in group]
CHORES = ("csv", "base64", "dates", "files")
SIZES = {"mix": "1000000", "nbody": "20000", "matrix": "120", "sieve": "1000000", "sort": "100000", "words": "50000", "route": "20000",
         "life": "128 20", "trees": "14 4", "shapes": "500000", "lru": "1000 100000", "snapshots": "10000", "parse": "4000 40", "vm": "50000",
         "markdown": "3000", "squeeze": "100000", "regex": "20000", "bigint": "200 40", "json": "5000", "digest": "400000 2000",
         "csv": "2000", "base64": "5000", "dates": "500", "files": "500"}
TINY = {"mix": "50", "nbody": "10", "matrix": "8", "sieve": "1000", "sort": "100", "words": "100", "route": "50", "life": "16 4", "trees": "4 2",
        "shapes": "2000", "lru": "10 200", "snapshots": "50", "parse": "50 2", "vm": "50", "markdown": "40", "squeeze": "200", "regex": "50",
        "bigint": "5 2", "json": "20", "digest": "100 3", "csv": "20", "base64": "100", "dates": "20", "files": "20"}
SEEDS = [(2774813107 + n * 7919) % 2**32 for n in range(24)]
ASK_S, LEAST, LIMIT_S, STARTS, EXTRAS = 1, 5, 300, 5, 3
FIELDS = {"name", "url", "skins"}
SKIN = {"name", "how", "tools", "version", "says", "fetch", "packages", "dev", "release", "ships"}


def need(ok, message):
    if not ok:
        raise ValueError(message)


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


# ---- cards

def check(lang, card, folder):
    """One folder is one language. Each way to run it is a skin, and every skin is clocked on its own."""
    need(re.fullmatch(r"[a-z0-9][a-z0-9-]{0,39}", lang), f"{lang}: use lower case letters, digits and dashes")
    need(set(card) == FIELDS, f"{lang}: fighter.json needs exactly {', '.join(sorted(FIELDS))}")
    for key in ("name", "url"):
        need(isinstance(card[key], str) and 0 < len(card[key]) <= 90, f"{lang}: {key} must be a short text")
    need(card["url"].startswith("https://"), f"{lang}: url must start with https://")
    need(isinstance(card["skins"], dict) and card["skins"], f"{lang}: skins needs at least one way to run")
    files = code.sources(folder)
    need(sum(f.stat().st_size for f in files) <= 1 << 20, f"{lang}: keep the source under 1 MiB")
    hits = sum(f.read_text(errors="replace").count(str(oracle.SALT)) for f in files)
    need(hits == 1, f"{lang}: the source must contain {oracle.SALT} exactly once, it has {hits}. The dev loop changes it")
    wanted = sorted(oracle.CHANGES)
    need(sorted(p.stem.lower() for p in code.changes(folder)) == wanted, f"{lang}: changes/ needs one file each for {', '.join(wanted)}")
    dockerfile = Path(folder) / "Dockerfile"
    stages = re.findall(r"(?mi)^FROM .+ AS (\S+)$", dockerfile.read_text()) if dockerfile.is_file() else []
    for name, skin in card["skins"].items():
        check_skin(f"{lang}-{name}", skin)
        for stage in (f"{name}-dev", f"{name}-app"):
            need(stage in stages, f"{lang}: the Dockerfile needs a stage called {stage}")
    return {f"{lang}-{name}": {**skin, "lang": lang, "kit": name, "skin": skin["name"], "name": card["name"], "url": card["url"]}
            for name, skin in card["skins"].items()}


def check_skin(ident, card):
    need(re.fullmatch(r"[a-z0-9][a-z0-9-]{0,59}", ident), f"{ident}: use lower case letters, digits and dashes")
    need(isinstance(card, dict) and set(card) == SKIN, f"{ident}: a skin needs exactly {', '.join(sorted(SKIN))}")
    short = lambda text: isinstance(text, str) and 0 < len(text) <= 300
    for key in ("name", "how", "says", "version"):
        need(short(card[key]), f"{ident}: {key} must be a short text")
    for key in ("fetch", "packages"):
        need(card[key] is None or short(card[key]), f"{ident}: {key} must be a command or null")
    need(card["tools"] and all(re.fullmatch(r"[A-Za-z0-9._+-]+", t) for t in card["tools"]), f"{ident}: tools are bare command names")
    for key in ("dev", "release"):
        need(isinstance(card[key], dict) and set(card[key]) == {"build", "run"}, f"{ident}: {key} needs exactly build, run")
        need(card[key]["build"] is None or short(card[key]["build"]), f"{ident}: {key} build must be a command or null")
        need(short(card[key]["run"]), f"{ident}: {key} run must be a command")
    need(card["ships"] and all(short(p) and not p.startswith("/") and ".." not in p for p in card["ships"]), f"{ident}: ships must stay inside the folder")


def pins(card):
    """What the numbers depend on. A fighter can change its name or slogan without a new season."""
    said = json.dumps({key: card[key] for key in ("tools", "fetch", "dev", "release", "ships")}, sort_keys=True)
    home = HOME / card["lang"]
    return {"commands": hashlib.sha256(said.encode()).hexdigest(),
            **{p.relative_to(home).as_posix(): digest(p) for p in [*code.sources(home), *code.changes(home), home / "Dockerfile"]}}


def load():
    """Every skin of every language, by id: c-gcc, c-clang, go-gc."""
    found = {}
    for path in sorted(HOME.glob("*/fighter.json")):
        skins = check(path.parent.name, json.loads(path.read_text()), path.parent)
        need(not found.keys() & skins, f"{path.parent.name}: a skin has the id of another one")
        found |= skins
    return found


def pick(roster, wanted):
    """"c" means every skin of C. "c-gcc" means that one."""
    ids = [k for k, card in roster.items() if not wanted or k in wanted or card["lang"] in wanted]
    known = set(roster) | {card["lang"] for card in roster.values()}
    need(set(wanted or ()) <= known, f"unknown fighters: {sorted(set(wanted or ()) - known)}")
    return sorted(ids)


def find(tool, override=None):
    path = shutil.which(override or tool)
    if not path:
        return None
    path = str(Path(path).absolute())
    if tool in ("rustc", "cargo") and (Path(path).parent / "rustup").is_file():  # the shim needs the real home folder, and fighters don't get one
        path = place.must([Path(path).parent / "rustup", "which", tool]).strip()
    return path


# ---- questions

def salt(rnd, step):
    """A number nobody has seen, for the edit."""
    return oracle.SALT + 8 * (2 * rnd + step + 1)


def tiny(jobs=(*JOBS, *CHORES)):
    return [f"{job} {SEEDS[0]} {TINY[job]}" for job in jobs]


def full(job):
    return [f"{job} {seed} {SIZES[job]}" for seed in SEEDS]


def answers():
    """Slow, so it happens before any clock runs. The dev loop asks only small questions."""
    asked = [question for job in JOBS for question in full(job)]
    with Pool() as pool:
        return dict(zip(asked, pool.map(oracle.answer, asked, chunksize=4)))


# ---- one skin

class Fighter:
    """Two places: `dev` starts over every round, `ring` holds the release build."""

    def __init__(self, root, ident, card, tools, share, container, known):
        self.ident, self.card, self.known, self.container = ident, card, known, container
        source = root / "source"
        home = HOME / card["lang"]
        if container:  # nothing left over from this machine goes in
            for path in code.sources(home):
                (source / path.relative_to(home)).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(path, source / path.relative_to(home))
            image = place.build_image(home, f"{card['kit']}-dev")
            self.make = lambda name, image=image: place.Box(root / name, source, image, share)
        else:
            shutil.copytree(home, source, ignore=shutil.ignore_patterns("fighter.json", "Dockerfile", "changes", *code.OUTPUTS - {"lib", "node_modules"}))
            self.make = lambda name: place.Here(root / name, source, tools, share / "clock")
        self.root = root
        self.salted = next((p.relative_to(source).as_posix(), p.read_text()) for p in source.rglob("*")
                           if p.is_file() and str(oracle.SALT) in p.read_text(errors="replace"))
        self.dev, self.ring = self.make("dev"), self.make("ring")
        for spot in (self.dev, self.ring):
            if card["fetch"]:
                spot.shell(card["fetch"])
            spot.keep()

    def ask(self, spot, argv, questions, seconds=0, tree=False, answer=oracle.right, limit=LIMIT_S):
        """Runs one command on these questions. Raises when an answer is wrong or late."""
        mail = spot.mail
        (mail / "questions").write_text("".join(q + "\n" for q in questions))
        seen = "/mail" if self.container else mail
        said = spot.clock(argv, *(["-t"] if tree else []), f"{seen}/questions", str(seconds), str(LEAST), str(limit), f"{seen}/errors")
        *lines, end = said.splitlines()
        wall, cpu, peak, family, status, signal = map(int, end.split()[1:])
        since, took, words = [], [], []
        for line in lines:
            a, b, *word = line.split(" ", 2)
            since.append(int(a))
            took.append(int(b))
            words.append(word[0] if word else "")
        for n, word in enumerate(words):
            question = questions[n % len(questions)]
            need(answer(question, word), f"{question}: wrong answer {word[:40]!r}")
        if status or signal or len(words) < len(questions) and not seconds or seconds and len(words) < LEAST:
            errors = (mail / "errors").read_text(errors="replace").strip()[-400:]
            raise ValueError(f"exit {status}, signal {signal} after {len(words)} answers: {errors}")
        return {"since": since, "took": took, "wall": wall, "cpu": cpu, "peak": peak, "family": family}

    def loop(self, number, tree=False):
        """Edit, build, test, as one step. Returns the time of the last right answer."""
        if number:
            name, text = self.salted
            self.dev.write({name: text.replace(str(oracle.SALT), str(number))})
            self.number = number
        dev = self.card["dev"]
        command = f"{dev['build']} </dev/null >&2 && exec {dev['run']}" if dev["build"] else f"exec {dev['run']}"
        done = self.ask(self.dev, ["sh", "-c", command], tiny(JOBS), tree=tree, answer=lambda q, said: oracle.right(q, said, self.number))
        return done["family"] if tree else done["since"][-1]

    def prepare(self):
        """The things measured once: the release build, the disk and the memory of a cold loop."""
        release, out = self.card["release"], {}
        builds = []
        if release["build"]:
            for _ in range(EXTRAS):
                self.ring.fresh()
                (self.ring.mail / "questions").write_text("")
                done = self.ask(self.ring, ["sh", "-c", f"{release['build']} >&2"], [], tree=True, limit=2 * LIMIT_S)
                builds.append([done["wall"], done["family"]])
        else:
            self.ring.fresh()
        self.argv = shlex.split(release["run"])
        self.ask(self.ring, self.argv, tiny(), answer=oracle.right)  # chores too
        self.try_changes()
        cold = []
        for n in range(EXTRAS):
            self.dev.fresh()
            cold.append(self.loop(salt(n, 0), tree=True))
        out = {"release": builds, "cold_memory": cold, "disk": self.disk()}
        return out

    def try_changes(self):
        """Every change request has to work before its size counts."""
        home, dev = HOME / self.card["lang"], self.card["dev"]
        self.dev.fresh()
        self.dev.write({code.original(home, change).relative_to(home).as_posix(): change.read_text() for change in code.changes(home)})
        command = f"{dev['build']} </dev/null >&2 && exec {dev['run']}" if dev["build"] else f"exec {dev['run']}"
        self.ask(self.dev, ["sh", "-c", command], oracle.CHANGE_QUESTIONS, answer=lambda q, said: said == oracle.changed(q))

    def disk(self):
        """[the app itself, what it needs to run, the whole workshop], beyond the empty image."""
        if not self.container:
            return None
        empty = place.empty_disk()
        workshop = self.dev.disk() - empty
        parcel = self.root / "parcel"
        parcel.mkdir()
        for path in self.card["ships"]:
            (parcel / path).parent.mkdir(parents=True, exist_ok=True)
            place.must(["docker", "cp", f"{self.ring.name}:/app/{path}", parcel / path])
        app = place.Box(self.root / "app", parcel, place.build_image(HOME / self.card["lang"], f"{self.card['kit']}-app"), self.ring.share)
        try:
            app.keep()
            app.fresh()
            whole, own = app.disk() - empty, app.disk("/app")
            self.ask(app, self.argv, tiny())  # proof that nothing is missing
        finally:
            app.close()
        return [own, whole - own, workshop]

    def fight(self, rnd):
        self.dev.fresh()
        out = {"cold": self.loop(salt(rnd, 0)), "warm": self.loop(salt(rnd, 1)), "still": self.loop(None)}
        starts = [self.ask(self.ring, self.argv, tiny(["mix"])) for _ in range(STARTS)]
        out["startup"] = [[s["since"][0], s["peak"]] for s in starts]
        out["jobs"] = {}
        for job in JOBS:
            done = self.ask(self.ring, self.argv, full(job), ASK_S, answer=lambda q, said: self.right(q, said))
            took = done["took"]
            curve = [took[2**n - 1] for n in range(20) if 2**n <= len(took)]
            out["jobs"][job] = [round(statistics.median(took[len(took) // 2:])), done["peak"], done["cpu"], done["wall"], len(took), curve]
        return out

    def right(self, question, said):
        want = self.known[question]
        return said == want or question.startswith("nbody ") and oracle.right(question, said)

    def close(self):
        for spot in (self.dev, self.ring):
            spot.close()


# ---- a season

def order(ids, rounds):
    """A shuffled card, then the same card backwards, so nobody always goes first."""
    rng, out = random.Random(20261230), []
    while len(out) < rounds:
        card = sorted(ids)
        rng.shuffle(card)
        out += [card, card[::-1]]
    return out[:rounds]


def machine(container):
    if platform.system() == "Darwin":
        cpu = place.must(["/usr/sbin/sysctl", "-n", "machdep.cpu.brand_string"]).strip()
        name = "macOS " + platform.mac_ver()[0]
    else:
        found = re.search(r"(?m)^model name\s*:\s*(.+)$", Path("/proc/cpuinfo").read_text())
        cpu, name = found[1] if found else "unknown CPU", platform.freedesktop_os_release().get("PRETTY_NAME", "Linux")
    env = os.environ
    run = f"{env['GITHUB_SERVER_URL']}/{env['GITHUB_REPOSITORY']}/actions/runs/{env['GITHUB_RUN_ID']}" if env.get("GITHUB_ACTIONS") else None
    return {"system": name, "arch": platform.machine(), "cpu": cpu, "cpus": os.cpu_count(), "ci_run": run,
            "image": place.BASE if container else None}


def season(ids=None, rounds=15, overrides=None, container=False, log=print):
    roster, overrides = load(), overrides or {}
    ids = pick(roster, ids)
    known = answers()
    data = {"schema": 2, "machine": machine(container), "rules": {name: digest(ROOT / name) for name in RULES}, "rounds": rounds,
            "answers": {job: [known[q] for q in full(job)] for job in JOBS}, "absent": {}, "order": [], "code": {}, "fighters": {}, "runs": []}
    with tempfile.TemporaryDirectory(prefix="arena-", ignore_cleanup_errors=True) as tmp:
        tmp = Path(tmp).resolve()
        share = tmp / "share"
        share.mkdir()
        place.compile_clock(share, container)
        fighters = {}
        try:
            for ident in ids:
                card, tools = roster[ident], {}
                hide = lambda text: scrub(str(text), tmp / ident, tools)
                try:
                    if not container:
                        tools = {t: find(t, overrides.get(f"{ident}:{t}")) for t in card["tools"]}
                        missing = [t for t, path in tools.items() if not path]
                        need(not missing, f"not installed: {', '.join(missing)}")
                    fighter = Fighter(tmp / ident, ident, card, tools, share, container, known)
                    fighters[ident] = fighter
                    version = fighter.dev.shell(f"{card['version']} 2>&1").strip().splitlines()[0][:120]
                    need(card["says"] in version, f"its version line says {version!r}, not {card['says']!r}")
                    once = fighter.prepare()
                    data["fighters"][ident] = {"version": version, "packages": packages(fighter), "pins": pins(card), **once}
                    log(f"{ident}: ready", flush=True)
                except (ValueError, OSError) as problem:
                    data["absent"][ident] = hide(problem)[:600]
                    if ident in fighters:
                        fighters.pop(ident).close()
                    log(f"{ident}: {data['absent'][ident]}", flush=True)
            need(fighters, "nobody could fight:\n" + "\n".join(f"{k}: {v}" for k, v in data["absent"].items()))
            for lang in sorted({roster[k]["lang"] for k in fighters}):
                data["code"][lang] = code.measure(HOME / lang)
            data["order"] = order(fighters, rounds)
            data["started"] = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
            for rnd, card in enumerate(data["order"]):
                for ident in card:
                    row = {"round": rnd, "fighter": ident}
                    try:
                        row |= fighters[ident].fight(rnd)
                    except ValueError as problem:
                        row["error"] = scrub(str(problem), tmp / ident, {})[:600]
                    data["runs"].append(row)
                log(f"round {rnd + 1} of {rounds}", flush=True)
            data["finished"] = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
        finally:
            for fighter in fighters.values():
                fighter.close()
    return data


def packages(fighter):
    """The exact versions that took part. The files only name ranges, and CI resolves them."""
    if not fighter.card["packages"]:
        return []
    try:
        return sorted({line.strip()[:120] for line in fighter.dev.shell(fighter.card["packages"]).splitlines() if line.strip()})[:40]
    except ValueError:
        return []


def scrub(text, root, tools):
    """Error text can hold local paths. Those stay home."""
    for old, new in [(str(root), "<box>"), *((path, f"<{t}>") for t, path in tools.items() if path), (str(ROOT), "<repo>"), (str(Path.home()), "<home>")]:
        text = text.replace(old, new)
    return text


def verify(data):
    """Work out every answer again and refuse a season that doesn't match this checkout."""
    need(data.get("schema") == 2, "this season is from older rules. Run a new one")
    need(data["rules"] == {name: digest(ROOT / name) for name in RULES}, "this season used other rules. Run a new one")
    roster = load()
    need(data["order"] == order(data["fighters"], data["rounds"]), "the order of play was changed")
    for ident, info in data["fighters"].items():
        need(ident in roster, f"{ident}: no such fighter")
        need(info["pins"] == pins(roster[ident]), f"{ident}: its source or commands changed since the season. Run a new one")
    need([(r["round"], r["fighter"]) for r in data["runs"]] == [(n, i) for n, card in enumerate(data["order"]) for i in card], "runs are missing or out of order")
    for run in data["runs"]:
        if "error" in run:
            continue
        need(set(run["jobs"]) == set(JOBS), f"{run['fighter']}: jobs are missing in round {run['round']}")
        numbers = [run["cold"], run["warm"], run["still"], *(n for s in run["startup"] for n in s), *(n for j in run["jobs"].values() for n in j[:5])]
        need(all(isinstance(n, int) and n > 0 for n in numbers), f"{run['fighter']}: empty reading in round {run['round']}")
    known = answers()
    need(data["answers"] == {job: [known[q] for q in full(job)] for job in JOBS}, "the published answers are wrong")
    return len(known)
