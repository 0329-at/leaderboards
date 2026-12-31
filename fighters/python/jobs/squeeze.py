from .kit import Dice, fnv


type Codes = dict[int, tuple[int, int]]


class Node:
    __slots__ = ("count", "id", "left", "right")

    def __init__(self, count: int, id: int, left: "Node | None" = None, right: "Node | None" = None) -> None:
        self.count, self.id, self.left, self.right = count, id, left, right


def plant(data: bytes) -> Node:
    counts = [0] * 256
    for byte in data:
        counts[byte] += 1
    nodes, made = [Node(count, i) for i, count in enumerate(counts) if count], 256
    while len(nodes) > 1:
        nodes.sort(key=lambda node: (node.count, node.id), reverse=True)
        a, b = nodes.pop(), nodes.pop()
        nodes.append(Node(a.count + b.count, made, a, b))
        made += 1
    return nodes[0]


def codes(node: Node, bits: int, size: int, table: Codes) -> Codes:
    if node.left and node.right:
        codes(node.left, bits << 1, size + 1, table)
        codes(node.right, bits << 1 | 1, size + 1, table)
    else:
        table[node.id] = (bits, size)
    return table


def pack(data: bytes, table: Codes) -> tuple[bytes, int]:
    out, hold, held, total = bytearray(), 0, 0, 0
    for byte in data:
        bits, size = table[byte]
        hold, held, total = hold << size | bits, held + size, total + size
        while held >= 8:
            held -= 8
            out.append(hold >> held)
            hold &= (1 << held) - 1
    if held:
        out.append(hold << 8 - held)
    return bytes(out), total


def unpack(packed: bytes, total: int, tree: Node) -> bytes:
    out, node = bytearray(), tree
    for i in range(total):
        child = node.right if packed[i >> 3] >> (7 - (i & 7)) & 1 else node.left
        assert child is not None
        if child.left is None:
            out.append(child.id)
            node = tree
        else:
            node = child
    return bytes(out)


def run(seed: int, n: int) -> int:
    dice = Dice(seed)
    data = bytes((dice.roll() & dice.roll()) >> 28 for _ in range(n))
    tree = plant(data)
    packed, total = pack(data, codes(tree, 0, 0, {}))
    return fnv(packed) ^ total if unpack(packed, total, tree) == data else 0
