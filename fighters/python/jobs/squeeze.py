from .kit import Dice, fnv


class Node:
    __slots__ = ("count", "id", "left", "right")

    def __init__(self, count, id, left=None, right=None):
        self.count, self.id, self.left, self.right = count, id, left, right


def plant(data):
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


def codes(node, bits, size, table):
    if node.left is None:
        table[node.id] = (bits, size)
    else:
        codes(node.left, bits << 1, size + 1, table)
        codes(node.right, bits << 1 | 1, size + 1, table)
    return table


def pack(data, table):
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
    return out, total


def unpack(packed, total, tree):
    out, node = bytearray(), tree
    for i in range(total):
        node = node.right if packed[i >> 3] >> (7 - (i & 7)) & 1 else node.left
        if node.left is None:
            out.append(node.id)
            node = tree
    return out


def run(seed, n):
    dice = Dice(seed)
    data = bytes((dice.roll() & dice.roll()) >> 28 for _ in range(n))
    tree = plant(data)
    packed, total = pack(data, codes(tree, 0, 0, {}))
    return fnv(packed) ^ total if unpack(packed, total, tree) == data else 0
