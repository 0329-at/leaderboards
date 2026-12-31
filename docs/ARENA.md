# House rules

This page says exactly what is measured and how a winner is decided.

## Who fights

A fighter is a language. A skin is one way to run it, such as GCC or Clang for C.
All skins of a language share one source folder. Every skin is measured on its
own, and the best one holds the language's place on the ladder.

## The programs

Every language brings 24 small programs in one executable. It uses its standard
library first, then the package most people use for that job, and handwritten code
only when neither exists.

| Group | Programs |
|---|---|
| Numbers | mix, nbody, matrix, sieve |
| Data | sort, words, route, life |
| Objects | trees, shapes, lru, snapshots |
| Text and tools | parse, vm, markdown, squeeze |
| Library | regex, bigint, json, digest |
| Chores, not timed | csv, base64, dates, files |

[JOBS.md](JOBS.md) says what each one does.

The program reads one question per line, such as `sieve 2774813107 1000000`, and
answers with eight hex digits. `engine/oracle.py` works out each answer on its own.
One wrong answer, crash or timeout (300 seconds) and that skin has no numbers for
the season. A missing toolchain means 0 bouts, never a zero.

## The six stats

Lower is better in all of them. Each one exists for every language, compiled or not.

| Stat | Parts, equal weight | A full win |
|---|---|---|
| Expressiveness | **Size**: tokens in the source, comments removed, counted with the o200k tokenizer | 2 times |
| | **Boilerplate**: how many times smaller gzip makes the source | 1.25 times |
| | **Change**: tokens added and removed for eight change requests | 2 times |
| Dev loop | **Session**: one loop from a clean copy, then ten more, each after an edit. Their times added up | 8 times |
| Startup | **Time** from process start to the first tiny answer | 8 times |
| | **Memory** of that process | 8 times |
| Peak | One reading per group: the geometric mean of its four jobs, warmed up | 8 times |
| Memory | One reading per group: the most each job needed beyond a program that just started, at least 1 MiB | 8 times |
| Disk | **To ship it**: the app and everything it needs to run | 16 times |
| | **To work on it**: toolchain, packages and caches | 16 times |

Compile time is part of the dev loop, so nobody needs a compiler to be measured.
Disk is every file that an image has and the same empty Debian doesn't, plus what grew. A season fought outside
Docker has no Disk numbers, and that round is nobody's.

### How the dev loop works

Every language has one program with all 24 jobs and chores in it, and that program has a
CI of its own. One loop is everything a developer waits for after an edit:

1. The type and safety checks.
2. The build.
3. 24 unit tests, one per program.
4. The program itself, until it has given 24 right answers.

A session is one loop in a clean copy of the project and then ten more in the same place.
Before each one a number changes in the code and in the unit test that goes with it. The
reading is the sum of the eleven times, so there is one number per language.

The unit tests use the tool the language's people use: `go test`, `cargo test`,
`zig build test`, `hd test`, `node --test`, `bun test`, unittest, minitest, JUnit, and a
plain `make test` for C. Nothing is read from a tool's output. It has to exit with 0.

**Clean copy** means a project nobody has built yet, on a machine where the language has
been used before. So an image may compile what comes with its toolchain ahead of time:
Go's standard library, Zig's build system, Python's own modules. It may not touch the
project or its packages.

### The bar to get in

**Types have to be checked before anything runs.** By the compiler, or by the checker its
people really use: mypy for Python, Steep for Ruby, tsc for TypeScript. Otherwise a language
could win the dev loop by not looking.

**A read past the end of an array can't go unnoticed.** Most languages stop by themselves. C
runs its unit tests with the address and undefined behaviour sanitizers, after a static analyzer.

Type annotations and signature files are source code, so they count for Expressiveness. So do
types written in comments, as Ruby's checker reads them.

None of this is taken on trust. Before the first round:

- each of the 24 unit tests gets one wrong answer to expect, and has to fail;
- `broken/types/` puts a type mistake in, and the check has to fail before anything runs;
- `broken/memory/` puts a read past the end in, and the loop has to fail.

### How Peak is timed

`engine/clock.c` starts the program, sends a question, and times the answer from
outside. It asks for at least one second and at least five answers. The reading is
the median of the second half, so a JIT gets its warm-up. The first answer and the
warm-up curve are kept in the season too.

### Shown, but not scored

- The memory a clean dev loop needs. It has its own belt.
- The clean optimized build, a rebuild with nothing changed, processors used,
  source size, and the size per app when 10 or 100 apps share a runtime.

## Who wins a round

A season has 15 rounds. Every language has a machine of its own in CI, and they all run
at the same time. In each round every skin of that language does everything once, one at
a time, in shuffled order. Every second round runs the order backwards.

CI hands out more than one kind of processor, so every language looks at its machine first
and gives the wrong ones back. The machines have to be alike: the same processor, number of
threads, system and base image. In every round each machine also does a yardstick, a small
piece of work that is the same for everybody: arithmetic, then jumps through 32 MiB of memory.
A language whose machine is more than 5% away from the middle one in arithmetic is refused.
Memory access differs by more than that on one machine from round to round, so it is only
reported. The readings are never corrected with it. Neighbours on a shared machine still make a difference. The
medians over 15 rounds take out most of that, not all of it, so read a gap of a few percent
between two languages with care.

`fight` without `merge` puts everybody on one machine and shuffles them all together.

Two skins are compared by their medians over all rounds. The better number wins the
stat, however small the gap. Only two equal numbers are a dead heat, and count as zero.
A belt goes to a skin that beats every skin of every other language. It is vacant only
when nobody was measured, or when the first two are equal.

A tiny gap can turn around in the next season. The results page says so: it calls a
leader clear only when, over at least 8 paired rounds, the 95% interval of the median gap
is entirely on one side and above 1% of a full win, which is about 2% in time. The
interval is found by counting ranks, so it assumes nothing about the noise.

## Who wins a fight

    lead  = log(times better) / log(full win), at most 1
    score = 50 + 50 x the average lead over six stats

Eight times faster is a full lead, five times is 0.77, and 1.1 times is 0.05. So one
big win beats several tiny losses. An average lead under 0.01 shows as 50 to 50, and is a draw. The life bar
shows the same leads, so the gap between the two bars is the gap in score. 70 to 30
or better is a knockout.

A skin's ladder score is its average against every other language. A language counts
once, however many skins it has.

## What counts as a big win

A round ends in one of five ways: big win, win, draw, loss or big loss. The gap that
makes a win big is worked out from the season, separately for each stat. Every pair of
fighters is compared, and the widest third of those fights are big wins. If fewer fights
had a winner at all, at most half of the wins are big, so a stat where most are equal
doesn't hand them out for nothing.

Every win names a special move. A big win also gets the close-up and the effects. It is worth no extra points: the score
already counts the size of the gap.

## Writing a special move

Moves live under `moves` in `fighters/<language>/look.json`, at most six for each language:

```json
"cargo-drop": {
  "name": "Cargo Drop",
  "feature": "Packages from crates",
  "icon": "box",
  "script": "@windup leap hammer",
  "fx": ["spotlight at=them color=gold", "drop shape=crate size=2 > quake + fountain shape=gear"]
}
```

`feature` is something the language really has. Which move comes out is drawn at random,
and nobody repeats one until they have used them all. A move says nothing about a stat.

`script` moves the body. A space means then, `+` at the same time, `|` one of these.
The words are in `web/src/motion/moves.ts`.

`fx` is everything else. Each line starts together. In a line, `>` means then and `+` means
at the same time. Whatever flies or lands is timed to hit with the last blow. Start a line
with `@start`, `@first`, `@land` or `@end`, plus or minus milliseconds, to set the time yourself.

| Kind | Effects |
|---|---|
| Before the hit | gather, aura, runes, orbit, shell, static, countdown, scroll, steam, spotlight, heartbeat, clones, glitch |
| On its way | laser, fireball, volley, wave, swarm, boomerang, throw, drop, rain, roller, snake, chain, whip, crack, stream, tornado, bounce, fork |
| The hit | blast, shockwave, slash, shatter, pillar, spikes, implode, freeze, burn, zap, stamp, fireworks, splash, fountain, dizzy, cage, press, sweep, bubbles |
| The mood | dark, tint, embers, snow, coderain, grid, quake, slowmo, speedlines |

After an effect you can write:

- `at=me`, `at=them`, `at=mid`, `at=sky` or `at=feet`
- `color=own`, `color=rival`, a palette (fire, ice, gold, toxic, void, blood, sky, white, steel, rainbow) or a hex colour
- `size=1.5`, `n=12` for how many, `ms=600` for how long
- `text=vec!` for lettering, with `_` for a space
- `shape=crate` for a solid object from `engine/assets/effects.json`, or `shape=logo`. A
  language can bring its own outlines under `"shapes"`
- `x3/140` to repeat it three times, 140 ms apart

`$boom` is a combo, a ready-made mix from `engine/assets/effects.json`. Every effect has its
own sound, so there is nothing to choose there. A wrong word fails the tests and says what
would have been right.

## Playing it yourself

The Play button hands you your fighter. You move, block, kick and use special moves against
a computer rival with five levels. It is a game: nothing you do there changes a score, a belt
or the ladder, and the moves are equally strong for every language.

## The results page

`docs/results/index.html` shows the same season without the game: 95% intervals for every
metric, every job, every pair, the method and its limits. `engine/report.py` writes it.
The interval of a score comes from drawing the rounds again with replacement, 200 times.

## What the numbers don't say

These are small programs on one machine. They rank these entries, not whole
languages. Size and Change also depend on who wrote the program. Results name their
machine. A season from someone's own computer is labelled that way on the site.

On macOS a freshly built program is scanned on its first start. That makes the dev
loop slower for compiled languages than it is on Linux.

## Seasons

`docs/data/season.json` holds the readings of every round, the exact versions, and
hashes of the engine, the sources and the commands. The files in `fighters/` name
version ranges. CI resolves them when it builds the images, and the season records
what it got.

Languages never share a machine, so they don't have to be measured on the same day either.
A season holds the newest numbers of every language that still fit the checkout. They fit
when they were measured with the same rules, and when the language's source, commands and
list of skins are the same as now. So a new language is measured alone and joins the others,
and a changed one is measured alone and replaces its old numbers. Only a change of the rules
(`RULES` in `engine/bench.py`) starts everybody from zero. The results page says on which day
each skin was measured and links to that CI run.

- `python3 arena.py due OLD.json` lists the languages without numbers that fit.
- `python3 arena.py merge NEW.json --old OLD.json --out FILE` puts them together. Every new
  file has to fit. Old numbers that don't are left out, and it says why.
- `python3 arena.py verify` works out every answer again and refuses a season that doesn't
  match the checkout.

The versions of the others get older meanwhile. Start the `Season` workflow with the name of
a language to measure it with its newest version, or with `all` for everybody.

When `main` changes or a season ends, the `Site` workflow does the same merge, builds the page
and puts it on the `gh-pages` branch. Trials and pull requests never get there. The page keeps
its season until every language on it has numbers that fit, also when the rules change.
