import json

from .kit import MASK, Dice


def people(dice, n):
    for i in range(n):
        yield {
            "id": i,
            "name": dice.word(),
            "score": dice.roll() >> 12,
            "good": dice.roll() >> 31 == 1,
            "tags": [dice.word() for _ in range(dice.roll() >> 30)],
        }


def run(seed, n):
    text, total = json.dumps(list(people(Dice(seed), n))), 0
    for person in json.loads(text):
        total = total * 31 + person["id"] + len(person["name"]) + len(person["tags"]) & MASK
        if person["good"]:
            total = total + person["score"] & MASK
    return total
