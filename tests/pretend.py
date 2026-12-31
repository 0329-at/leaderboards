"""Invented numbers, so the page can be tested before anybody has been measured. They never leave the tests."""
import json
from pathlib import Path
import random
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from engine import bench, code, roster

MS, MIB = 10**6, 2**20
COMPILED = {"c", "go", "hd", "rust", "zig"}


def measured(rounds=8, seed=4):
    """Shaped like docs/data/numbers.json. Every skin in the repo ran, and compiled languages came out quick and slow to build."""
    dice, stick, cards = random.Random(seed), random.Random(1), bench.load()
    made = {**roster.published(), "machine": {"system": "Pretend", "arch": "none", "cpu": "INVENTED TEST DATA", "cpus": 1, "ci_run": None, "image": "debian"},
            "rounds": rounds, "yardstick": [[stick.randint(99, 101) * MS, stick.randint(97, 103) * MS] for _ in range(rounds)], "absent": {}, "fighters": {}, "runs": [], "started": "2000-01-01T00:00:00+00:00", "finished": "2000-01-01T00:00:00+00:00",
            "code": {lang: code.measure(bench.HOME / lang) for lang in sorted({c["lang"] for c in cards.values()})}}
    made["order"] = bench.order(cards, rounds)
    traits = {}
    for ident, card in cards.items():
        quick = card["lang"] in COMPILED
        traits[ident] = {"speed": dice.uniform(0.8, 2.5) if quick else dice.uniform(3, 60), "warm": dice.uniform(500, 2500) if quick else dice.uniform(80, 400),
                         "start": dice.uniform(2, 8) if quick else dice.uniform(20, 60), "memory": dice.uniform(1, 9) if quick else dice.uniform(10, 60),
                         "jobs": {job: dice.uniform(0.5, 2) for job in bench.JOBS}}
        made["fighters"][ident] = {"version": f"{card['skin']} 1.0", "packages": [], "pins": bench.pins(card), "cold_memory": [int(dice.uniform(50, 900) * MIB)] * 3,
                                   "disk": [int(dice.uniform(low, high) * MIB) for low, high in ((1, 5), (1, 190), (60, 900))],
                                   "release": [] if card["release"]["build"] is None else [[int(dice.uniform(3000, 20000) * MS), 500 * MIB]] * 3}
    for n, bill in enumerate(made["order"]):
        for ident in bill:
            its = traits[ident]
            def about(value, unit):
                return int(value * unit * dice.uniform(0.97, 1.06))
            jobs = {}
            for job, bias in its["jobs"].items():
                spent = about(2 * its["speed"] * bias, MS)
                jobs[job] = [spent, int((its["memory"] * (1 + bias * 2) + 2) * MIB), 10**9, 10**9, 500, [spent * 3, spent]]
            made["runs"].append({"round": n, "fighter": ident, "loop": [about(its["warm"] * 5, MS), *(about(its["warm"], MS) for _ in range(bench.LOOPS - 1))], "still": about(its["warm"] / 2, MS),
                                 "startup": [[about(its["start"], MS), int((its["memory"] + 2) * MIB)] for _ in range(5)], "jobs": jobs})
    return made


if __name__ == "__main__":
    json.dump(roster.data(measured()), sys.stdout)
