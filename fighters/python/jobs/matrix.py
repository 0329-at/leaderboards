from .kit import MASK, Dice


def run(seed, n):
    dice = Dice(seed)
    a, b = ([[float((dice.roll() >> 8) % 1000) for _ in range(n)] for _ in range(n)] for _ in range(2))
    turned, total = list(zip(*b)), 0
    for row in a:
        for column in turned:
            cell = 0.0
            for p, q in zip(row, column):
                cell += p * q
            total = total * 31 + int(cell) & MASK
    return total
