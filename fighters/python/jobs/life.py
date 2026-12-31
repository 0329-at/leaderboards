from .kit import MASK, Dice


def step(grid: list[list[int]]) -> list[list[int]]:
    size, out = len(grid), []
    for y, row in enumerate(grid):
        above, below = grid[y - 1], grid[(y + 1) % size]
        line = []
        for x in range(size):
            left, right = x - 1, (x + 1) % size
            near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
            line.append(1 if near == 3 or near == 2 and row[x] else 0)
        out.append(line)
    return out


def run(seed: int, size: int, rounds: int) -> int:
    dice = Dice(seed)
    grid = [[int(dice.roll() >> 30 == 0) for _ in range(size)] for _ in range(size)]
    for _ in range(rounds):
        grid = step(grid)
    total = 0
    for row in grid:
        for cell in row:
            total = total * 31 + cell & MASK
    return total
