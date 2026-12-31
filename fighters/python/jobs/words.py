from .kit import Dice, fnv


def run(seed: int, n: int) -> int:
    dice = Dice(seed)
    counts: dict[str, int] = {}
    for _ in range(n):
        word = dice.word()
        counts[word] = counts.get(word, 0) + 1
    return sum(fnv(word.encode()) * count * count for word, count in counts.items()) & 0xFFFFFFFF ^ len(counts)
