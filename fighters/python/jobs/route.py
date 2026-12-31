from heapq import heappop, heappush
from sys import maxsize

from .kit import MASK, Dice


def run(seed: int, n: int) -> int:
    dice = Dice(seed)
    roads = [[(dice.roll() % n, 1 + (dice.roll() >> 24)) for _ in range(4)] + [((i + 1) % n, 200)] for i in range(n)]
    best, queue = [maxsize] * n, [(0, 0)]
    best[0] = 0
    while queue:
        far, at = heappop(queue)
        if far > best[at]:
            continue
        for to, cost in roads[at]:
            if far + cost < best[to]:
                best[to] = far + cost
                heappush(queue, (far + cost, to))
    total = 0
    for far in best:
        total = total * 31 + far & MASK
    return total
