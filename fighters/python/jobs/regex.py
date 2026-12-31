import re

from .kit import MASK, Dice

PATTERN = re.compile(r"[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)")


def letter(dice: Dice, n: int) -> str:
    pieces = []
    for _ in range(n):
        kind = dice.roll() >> 30
        piece = dice.word()
        if kind in (0, 2):
            piece += str(dice.roll() >> 20 & 255)
        if kind < 3:
            piece += "@" + dice.word() + "."
            piece += "xyz" if kind == 2 else ("com", "org", "net")[dice.roll() % 3]
        pieces.append(piece)
    return " ".join(pieces)


def run(seed: int, n: int) -> int:
    total = 0
    for match in PATTERN.finditer(letter(Dice(seed), n)):
        total = total * 31 + match.end() & MASK
    return total
