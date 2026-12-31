from collections import Counter

from .kit import MASK, Dice, fnv


def run(seed: int, n: int) -> int:
    dice, total = Dice(seed), 0
    counts = Counter(dice.word() for _ in range(n))
    for word, count in sorted(counts.items(), key=lambda entry: (-entry[1], entry[0]))[:10]:
        total = total * 31 + fnv(word.encode()) + count & MASK
    return total
