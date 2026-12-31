from typing import NamedTuple

from .kit import MASK, Dice


class Node(NamedTuple):
    key: int
    left: "Node | None" = None
    right: "Node | None" = None


def insert(node: Node | None, key: int) -> Node:
    """Returns a new tree and leaves the old one as it was."""
    if node is None:
        return Node(key)
    if key < node.key:
        return Node(node.key, insert(node.left, key), node.right)
    if key > node.key:
        return Node(node.key, node.left, insert(node.right, key))
    return node


def run(seed: int, n: int) -> int:
    dice, versions = Dice(seed), []
    tree: Node | None = None
    for _ in range(n):
        tree = insert(tree, dice.roll() >> 12)
        versions.append(tree)
    total = 0
    for _ in range(n):
        node: Node | None = versions[dice.roll() % n]
        key, last = dice.roll() >> 12, 0
        while node is not None and last != key:
            last = node.key
            node = node.left if key < last else node.right
        total = total * 31 + last & MASK
    return total
