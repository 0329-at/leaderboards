from .kit import MASK


def run(x: int, steps: int) -> int:
    for i in range(steps):
        x = (x ^ x >> 13) * 1597334677 & MASK
        x = (x ^ x >> 15) + (i ^ 2654435761) & MASK
    return x
