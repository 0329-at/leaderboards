import csv
import io

from .kit import MASK, Dice

CITIES = ("cairo", "lima", "oslo", "tokyo")


def table(dice: Dice, n: int) -> str:
    out = io.StringIO()
    writer = csv.writer(out)
    writer.writerow(["city", "note", "amount"])
    for _ in range(n):
        city, quoted, note = CITIES[dice.roll() >> 30], dice.roll() >> 31, dice.word()
        if quoted:
            note += f', "{dice.word()}"'
        amount = dice.roll() >> 20
        writer.writerow([city, note, "n/a" if dice.roll() >> 29 == 0 else amount])
    return out.getvalue()


def run(seed: int, n: int) -> int:
    sums: dict[str, int] = {}
    bad = []
    for number, row in enumerate(csv.DictReader(io.StringIO(table(Dice(seed), n))), 1):
        try:
            amount = int(row["amount"])
        except ValueError:
            bad.append(number)
            continue
        sums[row["city"]] = sums.get(row["city"], 0) + amount + len(row["note"])
    total = 0
    for number in [*(sums.get(city, 0) for city in CITIES), *bad]:
        total = total * 31 + number & MASK
    return total
