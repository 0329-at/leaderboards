from .kit import MASK


class Node:
    __slots__ = ("left", "right", "value")

    def __init__(self, depth, x):
        self.value, self.left, self.right = x, None, None
        if depth:
            x = x * 1664525 + 1013904223 & MASK
            self.left = Node(depth - 1, x)
            self.right = Node(depth - 1, x + 1 & MASK)

    def sum(self):
        if self.left is None:
            return self.value
        return (self.left.sum() * 31 ^ self.right.sum()) + self.value & MASK


def run(seed, depth, rounds):
    kept, total = Node(depth, seed), 0
    for r in range(rounds):
        total = total * 33 + Node(depth, seed + r & MASK).sum() & MASK
    return total ^ kept.sum()
