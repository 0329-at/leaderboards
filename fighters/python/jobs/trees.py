from .kit import MASK


class Node:
    __slots__ = ("left", "right", "value")

    def __init__(self, depth: int, x: int) -> None:
        self.value = x
        self.left: Node | None = None
        self.right: Node | None = None
        if depth:
            x = x * 1664525 + 1013904223 & MASK
            self.left = Node(depth - 1, x)
            self.right = Node(depth - 1, x + 1 & MASK)

    def sum(self) -> int:
        left, right = self.left, self.right
        if left is None or right is None:
            return self.value
        return (left.sum() * 31 ^ right.sum()) + self.value & MASK


def run(seed: int, depth: int, rounds: int) -> int:
    kept, total = Node(depth, seed), 0
    for r in range(rounds):
        total = total * 33 + Node(depth, seed + r & MASK).sum() & MASK
    return total ^ kept.sum()
