from collections.abc import Iterator
import json
from typing import TypedDict

from .kit import MASK, Dice


class Person(TypedDict):
    id: int
    name: str
    score: int
    good: bool
    tags: list[str]


def people(dice: Dice, n: int) -> Iterator[Person]:
    for i in range(n):
        yield {
            "id": i,
            "name": dice.word(),
            "score": dice.roll() >> 12,
            "good": dice.roll() >> 31 == 1,
            "tags": [dice.word() for _ in range(dice.roll() >> 30)],
        }


def run(seed: int, n: int) -> int:
    text, total = json.dumps(list(people(Dice(seed), n))), 0
    everybody: list[Person] = json.loads(text)
    for person in everybody:
        total = total * 31 + person["id"] + len(person["name"]) + len(person["tags"]) & MASK
        if person["good"]:
            total = total + person["score"] & MASK
    return total
