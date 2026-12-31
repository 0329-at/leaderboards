from pathlib import Path

from .kit import MASK, Dice, fnv


def run(seed: int, n: int) -> int:
    dice, path, total = Dice(seed), Path("chore.txt"), 0
    path.write_text("".join(f"{dice.word()}\n" for _ in range(n)))
    with path.open() as lines:
        for line in lines:
            total = total * 31 + fnv(line.rstrip().encode()) & MASK
    path.unlink()
    return total
