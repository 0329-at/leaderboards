from .kit import MASK, Dice, fnv


def product(dice, n):
    value = 1
    for _ in range(n):
        value *= dice.roll() | 1
    return value


def run(seed, n, rounds):
    dice, total = Dice(seed), 0
    for _ in range(rounds):
        a = product(dice, n)
        b = product(dice, n)
        total = total * 31 + fnv(str(a * (b + 1)).encode()) & MASK
    return total
