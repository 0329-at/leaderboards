from itertools import combinations
from math import pi, sqrt

from .kit import Dice


class Body:
    __slots__ = ("x", "y", "z", "vx", "vy", "vz", "mass")

    def __init__(self, x: float, z: float, vy: float, mass: float) -> None:
        self.x, self.y, self.z = x, 0.0, z
        self.vx, self.vy, self.vz = 0.0, vy, 0.0
        self.mass = mass


def run(seed: int, steps: int) -> int:
    dice, sun = Dice(seed), 4 * pi * pi
    bodies = [Body(0.0, 0.0, 0.0, sun)]
    for i in range(1, 5):
        far = 3 * i + (dice.roll() >> 24) / 256
        bodies.append(Body(far, far / 16, sqrt(sun / far), sun / (1000 * i)))
    pairs = list(combinations(bodies, 2))
    for _ in range(steps):
        for a, b in pairs:
            x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
            near = x * x + y * y + z * z
            pull = 0.01 / (near * sqrt(near))
            p, q = b.mass * pull, a.mass * pull
            a.vx -= x * p
            a.vy -= y * p
            a.vz -= z * p
            b.vx += x * q
            b.vy += y * q
            b.vz += z * q
        for b in bodies:
            b.x += b.vx * 0.01
            b.y += b.vy * 0.01
            b.z += b.vz * 0.01
    energy = sum(b.mass * (b.vx * b.vx + b.vy * b.vy + b.vz * b.vz) / 2 for b in bodies)
    for a, b in pairs:
        energy -= a.mass * b.mass / sqrt((a.x - b.x) ** 2 + (a.y - b.y) ** 2 + (a.z - b.z) ** 2)
    return int(abs(energy) * 1e7 + 0.5)
