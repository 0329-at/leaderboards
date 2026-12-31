from .kit import MASK


def run(seed: int, n: int) -> int:
    top, total = n + seed % 1000, 0
    crossed = bytearray(top + 1)
    for i in range(2, top + 1):
        if not crossed[i]:
            total = total * 31 + str(i) & MASK
            for k in range(i * i, top + 1, i):
                crossed[k] = 1
    return total
