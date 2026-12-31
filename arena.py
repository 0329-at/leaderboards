#!/usr/bin/env python3
"""The arena's front door. Standard library only."""
import argparse
import json
from pathlib import Path
import sys

from engine import bench, season as seasons


def published(paths):
    """Earlier seasons. A trial has fewer rounds, and its numbers never count."""
    return [data for data in (json.loads(path.read_text()) for path in paths) if data.get("rounds", 0) >= seasons.LEAST]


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
    join = sub.add_parser("merge", help="make one season from new numbers and the seasons there were")
    join.add_argument("new", nargs="*", type=Path, help="files that fight --out wrote. All of them have to fit")
    join.add_argument("--old", nargs="*", default=[], type=Path, help="earlier seasons. Each language without new numbers gets its newest ones that still fit")
    join.add_argument("--out", type=Path, required=True)
    put = sub.add_parser("show", help="pick the season for the public page")
    put.add_argument("old", nargs="*", type=Path, help="earlier seasons, and languages that were measured since")
    put.add_argument("--page", type=Path, help="the season that is on the page now")
    put.add_argument("--out", type=Path, required=True)
    wait = sub.add_parser("due", help="list the languages that have to be measured")
    wait.add_argument("old", nargs="*", type=Path, help="earlier seasons")
    args = parser.parse_args()
    if args.do == "fight":
        season = bench.season(args.fighters, args.rounds, dict(t.split("=", 1) for t in args.tool), args.docker)
        answers = seasons.verify(season)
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
        season = seasons.merge([json.loads(path.read_text()) for path in args.new], published(args.old))
        answers = seasons.verify(season)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(season, separators=(",", ":")) + "\n")
        print(roster.table(season))
        print(f"{answers} right answers." + "".join(f"\n{w}" for w in roster.trouble(season)))
        return 0
    if args.do == "show":
        season = seasons.show(published(args.old), (published([args.page]) or [None])[0] if args.page and args.page.exists() else None)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(season, separators=(",", ":")) + "\n")
        return 0
    if args.do == "due":
        print(json.dumps(seasons.due(published(args.old), lambda line: print(line, file=sys.stderr))))
        return 0
    if args.do == "verify":
        if not bench.SEASON.exists():
            print("No season yet, so there is nothing to check.")
            return 0
        print(f"{seasons.verify(json.loads(bench.SEASON.read_text()))} answers checked again. All right.")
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
