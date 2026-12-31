from datetime import date, timedelta

from .kit import MASK, Dice, fnv

START = date(1970, 1, 1)


def run(seed: int, n: int) -> int:
    dice, total = Dice(seed), 0
    for _ in range(n):
        days = dice.roll() % 40000
        day = START + timedelta(days=days)
        text = day.isoformat()
        if (date.fromisoformat(text) - START).days != days:
            return 0
        total = total * 31 + fnv(f"{text} {day.isoweekday()}".encode()) & MASK
    return total
