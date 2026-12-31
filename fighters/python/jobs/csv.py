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
        writer.writerow([city, note, dice.roll() >> 20])
    return out.getvalue()


def run(seed: int, n: int) -> int:
    sums: dict[str, int] = {}
    for row in csv.DictReader(io.StringIO(table(Dice(seed), n))):
        sums[row["city"]] = sums.get(row["city"], 0) + int(row["amount"]) + len(row["note"])
    total = 0
    for city in CITIES:
        total = total * 31 + sums.get(city, 0) & MASK
    return total
