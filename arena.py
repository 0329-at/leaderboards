#!/usr/bin/env python3
"""The arena's front door. Standard library only."""
import argparse
import json
from pathlib import Path
import sys

from engine import bench


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="do", required=True)
    run = sub.add_parser("fight", help="clock fighters on this machine")
    run.add_argument("fighters", nargs="*", help="who fights; everybody when empty")
    run.add_argument("--rounds", type=int, default=15)
    run.add_argument("--docker", action="store_true", help="give everybody the same empty Linux. A real season needs this")
    run.add_argument("--tool", action="append", default=[], metavar="FIGHTER:TOOL=PATH")
    run.add_argument("--out", help="write the season here")
    run.add_argument("--all-must-show", action="store_true", help="fail when a toolchain is missing or an answer is wrong")
    sub.add_parser("verify", help="check the published season")
    page = sub.add_parser("render", help="write the game page, the results page and the README ladder from the season")
    page.add_argument("--check", action="store_true", help="only say whether the page is up to date")
    look = sub.add_parser("preview", help="see the site with numbers from your own machine, without publishing them")
    look.add_argument("season", type=Path, help="the file that fight --out wrote")
    sheet = sub.add_parser("review", help="one page about one language, for whoever reviews it")
    sheet.add_argument("lang", help="the name of its folder in fighters/")
    sheet.add_argument("--base", help="also list what changed outside the folder since this commit")
    ci = sub.add_parser("ci", help="write the workflow file of every language")
    ci.add_argument("--check", action="store_true", help="only say whether they are up to date")
    join = sub.add_parser("merge", help="make one season from files with one language each")
    join.add_argument("seasons", nargs="+", type=Path, help="files that fight --out wrote")
    join.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    if args.do == "fight":
        season = bench.season(args.fighters, args.rounds, dict(t.split("=", 1) for t in args.tool), args.docker)
        answers = bench.verify(season)
        if args.out:
            Path(args.out).write_text(json.dumps(season, separators=(",", ":")) + "\n")
        from engine import roster
        print(roster.table(season))
        wrong = roster.trouble(season)
        print(f"{answers} right answers." + "".join(f"\n{w}" for w in wrong))
        return bool(args.all_must_show and (wrong or season["absent"]))
    if args.do == "ci":
        from engine import ci
        return ci.write(args.check)
    if args.do == "merge":
        from engine import roster
        season = bench.merge([json.loads(path.read_text()) for path in args.seasons])
        answers = bench.verify(season)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(season, separators=(",", ":")) + "\n")
        print(roster.table(season))
        print(f"{answers} right answers." + "".join(f"\n{w}" for w in roster.trouble(season)))
        return 0
    if args.do == "verify":
        if not bench.SEASON.exists():
            print("No season yet, so there is nothing to check.")
            return 0
        print(f"{bench.verify(json.loads(bench.SEASON.read_text()))} answers checked again. All right.")
        return 0
    if args.do == "review":
        from engine import review
        print(review.sheet(args.lang, args.base))
        return 0
    from engine import page as site
    if args.do == "preview":
        return site.preview(args.season)
    return site.render(args.check)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except ValueError as problem:
        sys.exit(f"arena: {problem}")
