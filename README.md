# CompilerBench

**Everyone shipped a language this weekend. Did yours fight?**

This is the arena. Languages walk in, do the same jobs on the same kind of
machine, and get clocked. Get one answer wrong and you're out. Beat everybody at something
and you wear the belt until somebody comes to take it.

- **[Choose your fighter](https://compilerbench.github.io/leaderboards/)**. Pick two, change skins, hit Fight, share the link. Lost? Grab the controls and beat them yourself
- **[See who's on top](https://compilerbench.github.io/leaderboards/#/rankings)**
- **[Just the numbers](https://compilerbench.github.io/leaderboards/results/)**. No fists: charts, intervals and method, ready for a serious reply
- **[Get in the ring](CONTRIBUTING.md)**. One folder, one pull request
- **[House rules](docs/ARENA.md)**, for when someone in the replies says it's rigged

## The ladder

<!-- LADDER: START -->
No season yet. The ladder is empty and every belt is up for grabs.
<!-- LADDER: END -->

Lower is better in every column. Bold means that language holds the belt.

## House rules

1. **Right first, fast second.** A separate Python program checks every answer.
   One wrong answer and you have no numbers at all.
2. **Everybody gets every round.** Compiled, interpreted, JIT, VM, all welcome.
   Compiling is just part of your edit-to-green loop. JITs get their warm-up.
3. **Win big or don't bother.** Eight times faster is a full win. Five times faster
   in one round beats 1.1 times quicker in another.
4. **A win is a win.** The better median takes the round, however small the gap. Only the
   same number twice is a dead heat. The results page tells you which leads could flip.
5. **Nobody types in a score.** The raw season is in
   [docs/data/season.json](docs/data/season.json). The page is built from it.

## Think it's rigged? Run it yourself

You need Python 3.11 or later, a C compiler for the clock, and any languages you
want to watch fight.

    python3 arena.py fight                    # everybody you have installed
    python3 arena.py fight rust go --rounds 8 # just these two
    python3 arena.py fight --docker           # everybody, on the same empty Linux
    python3 arena.py fight --out mine.json    # keep the numbers
    python3 arena.py preview mine.json        # see the site with them, just for you
    python3 arena.py verify                   # check every published answer again

## Under the hood

| Part | Where |
|---|---|
| Fighters: source and how to run it | [fighters/](fighters) |
| Clock, answers, scoring, page data | [engine/](engine) |
| The game | [web/](web/README.md) |
| What GitHub Pages serves | [docs/](docs) |

The first C compiler pilot (`bench.py` and friends) still works. Its data stays
in [docs/data](docs/data), and it no longer writes the front page.
