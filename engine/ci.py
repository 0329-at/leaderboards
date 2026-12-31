"""One small workflow file per language. They all say the same, so nobody writes them by hand and nobody has to review them."""
from engine import bench

FOLDER = bench.ROOT / ".github/workflows"
TEXT = """# Written by `python3 arena.py ci`. Don't edit: every language gets the same.
name: '{name}'
on:
  pull_request:
    paths:
      - 'fighters/{lang}/**'
      - 'engine/**'
      - 'arena.py'
      - '.github/workflows/attempt.yml'
      - '.github/workflows/lang-{lang}.yml'
  workflow_dispatch:
    inputs:
      rounds:
        description: 'Rounds. A season needs 15'
        type: string
        default: '15'
permissions:
  contents: read
concurrency:
  group: {lang}-${{{{ github.ref }}}}
  cancel-in-progress: true
jobs:
  fight:
    uses: ./.github/workflows/attempt.yml
    with:
      lang: {lang}
      rounds: ${{{{ inputs.rounds || '1' }}}}
      # A pull request only has to get every answer right, on any machine. Numbers for a season need the season's processor.
      cpu: ${{{{ inputs.rounds && 'Neoverse-N2' || '' }}}}
      last: true
"""


def files():
    """{path: text} for every folder in fighters/."""
    names = {card["lang"]: card["name"] for card in bench.load().values()}
    return {FOLDER / f"lang-{lang}.yml": TEXT.format(lang=lang, name=name.replace("'", "''")) for lang, name in sorted(names.items())}


def write(check=False):
    want, there = files(), set(FOLDER.glob("lang-*.yml"))
    wrong = [p for p, text in want.items() if p not in there or p.read_text() != text] + sorted(there - set(want))
    if check:
        print("\n".join(f"{p.relative_to(bench.ROOT)} is out of date. Run python3 arena.py ci" for p in wrong) or "Every language has its workflow.")
        return bool(wrong)
    for path in wrong:
        if path in want:
            path.write_text(want[path])
        else:
            path.unlink()
        print(f"{'Wrote' if path in want else 'Removed'} {path.relative_to(bench.ROOT)}.")
    return False
