# Get in the ring

You bring a program, not a number. CI builds it, runs it and checks every answer.
Your folder is the whole entry.

## 1. Make your folder

    fighters/your-lang/
      fighter.json     how to build and run you
      Dockerfile       what you need, from an empty Debian
      main.yours       the 24 programs
      changes/         eight of those files again, with a change request done
      logo.svg         your mark (optional)
      look.json        your colours, moves and trash talk (optional)

Start from the fighter closest to you: [Go](fighters/go) for a compiler,
[Python](fighters/python) for an interpreter, [Java](fighters/java) for a VM.

`fighter.json` has your `name`, your `url` and your `skins`. A skin is one way to run
you. One is enough. Two compilers are two skins, and the best one fights for the ladder.

| Field of a skin | What goes in it |
|---|---|
| `name`, `how` | What it is called, and how it runs: "Compiled to machine code by LLVM" |
| `tools` | The commands you need, such as `["go"]` |
| `version`, `says` | How to ask for your version, and a text the answer must contain |
| `fetch` | Gets your packages, once, with a network. Or `null` |
| `packages` | Lists the exact package versions you ended up with. Or `null` |
| `dev` | `build` and `run` for the edit loop. Your debug build |
| `release` | `build` and `run` for everything else. Your optimized build |
| `ships` | The files somebody needs to run you |

`build` is `null` if there is nothing to build. Commands run in your folder.

The `Dockerfile` needs two stages per skin: `<skin>-dev` with everything to build you,
and `<skin>-app` with only what it takes to run what you ship.

## 2. Do the jobs

Your program reads one question per line and prints eight lower case hex digits for
each, then flushes. It ends when the input does.

    mix 2774813107 50
    words 2774813107 100

[The Python fighter](fighters/python) is the easiest one to read. The number
`2654435761` must be in your source exactly once, because the dev loop changes it.

Write what people really write in your language. Standard library first. If it has a
gap, use the package everybody uses. Write it by hand only when there is neither. No
answers worked out ahead of time.

Name version ranges, not lock files. CI picks the newest and the season writes it down.

## 3. Do the change requests

`changes/` holds a full copy of each changed file. The arena builds with all eight
changes in place, checks the answers, and counts the tokens you touched. The same
eight in every language: shapes, vm, parse, words, lru, sort, markdown and csv.
Compare a file with its copy in [fighters/python/changes](fighters/python/changes).

## 4. Try it

    python3 arena.py fight your-lang python --rounds 1

If the tool isn't on your PATH: `--tool your-lang-skin:yours=/path/to/yours`. Add
`--docker` to run it the way CI does.

## 5. Give it a face and some moves

All optional, all for show. None of it touches a result, and none of it is code. It is
two files in your folder, and [Java's](fighters/java/look.json) shows everything.

**`logo.svg`** is a plain SVG: `viewBox="0 0 24 24"`, a `<title>` that says whose mark it
is, and one `<path fill="#rrggbb" d="…"/>` for each colour. It gets printed on the front
of your fighter's box. Without one you fight as your initials. A skin can have a badge
too: `logo-<skin>.svg`.

**`look.json`** has:

- **`color`, `tile`:** your colour, and the colour of the box behind the logo. A visitor
  can recolour you. `paint` says whether that paints the `tile` or the `ink`.
- **`skins`:** what each skin wears. `gear` is the name of a piece in
  [gear.json](engine/assets/gear.json), or your own list of parts: `horn`, `cone`, `ball`,
  `band`, `bar`, `tank`, `panel` (any SVG path) and `cloth`. Give each a place and a size,
  and let it `flap`, `slide` or `burn` if you like. The same list draws it in 3D and in 2D.
- **`moves`:** up to six special moves, each named after a feature you really ship. This
  is a whole one, close-up, fireworks, sound and all:

      "hotspot": {"name": "HotSpot", "feature": "Code that heats up gets compiled", "icon": "flame",
                  "script": "charge leap hammer|slamdown backflip",
                  "fx": ["heartbeat color=fire", "pillar color=fire > $boom + burn"]}

  `script` is what the body does and `fx` is what everybody sees and hears. Every word
  goes with every other. Win a round and one of your moves is drawn at random. Win it
  big and it gets the whole show. [docs/ARENA.md](docs/ARENA.md#writing-a-special-move) has
  the words.
- **`entrance`, `victory`, `defeat`:** how you walk on, win and lose. The choices are in
  [showtime.json](engine/assets/showtime.json).
- **`lines`:** your trash talk, by mood. `{me}` and `{them}` become names. No digits,
  because numbers come from measurements.
- **`rivals`:** what you and one other language say only to each other. Under `meet` you
  open and then take turns. `me` and `them` have the lines for the fight.

## 6. See what the reviewer sees

    python3 arena.py review your-lang
    python3 arena.py render

The first prints one page: what you run, what you download, any line that looks unusual
for a benchmark, and your moves and lines. If that page is short, the review is too. The
second puts you in `docs/index.html`, so you can open it and watch yourself fight. Don't
commit the page. Your folder is the whole pull request.

## 7. Open the pull request

CI runs your fighter for one round on a throwaway machine. Green means every answer
was right. The same run has the review page and a `site-preview` to download, open and
play. Your language joins the page with the next season.

A season is 15 rounds with everybody on one machine. A maintainer starts it from
the Actions tab. Numbers from different machines never mix.

## Translate it

Copy `web/src/words/english.json` to a file named after your language's Steam code,
such as `italian.json`, translate what you like, and add one line to `KNOWN` in
[words.ts](web/src/lib/words.ts). What you leave out stays English. Rewrite the jokes
so they are funny in your language. Don't translate them word for word.

## Change the game

See [web/README.md](web/README.md).
