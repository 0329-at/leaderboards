module jobs.squeeze;

import std.container : heapify;

import jobs.kit;

struct Node {
    uint count, id;
    Node* left, right;
}

struct Code {
    uint bits, size;
}

struct Packed {
    ubyte[] data;
    uint size;
}

Node* plant(const ubyte[] data) {
    uint[256] counts;
    foreach (b; data)
        counts[b]++;
    Node*[] nodes;
    foreach (uint id, count; counts)
        if (count)
            nodes ~= new Node(count, id);
    auto queue = nodes.heapify!((a, b) => a.count > b.count || a.count == b.count && a.id > b.id);
    for (uint id = 256; queue.length > 1; id++) {
        auto left = queue.removeAny, right = queue.removeAny;
        queue.insert(new Node(left.count + right.count, id, left, right));
    }
    return queue.front;
}

void fill(ref Code[256] codes, const Node* node, Code code = Code()) {
    if (!node.left) {
        codes[node.id] = code;
        return;
    }
    codes.fill(node.left, Code(code.bits << 1, code.size + 1));
    codes.fill(node.right, Code(code.bits << 1 | 1, code.size + 1));
}

Packed pack(const ubyte[] data, const ref Code[256] codes) {
    Packed packed;
    uint hold, held;
    foreach (b; data) {
        const code = codes[b];
        hold = hold << code.size | code.bits;
        held += code.size;
        packed.size += code.size;
        while (held >= 8) {
            held -= 8;
            packed.data ~= cast(ubyte)(hold >> held);
        }
    }
    if (held)
        packed.data ~= cast(ubyte)(hold << 8 - held);
    return packed;
}

ubyte[] unpack(const Packed packed, const Node* tree) {
    ubyte[] data;
    const(Node)* node = tree;
    foreach (i; 0 .. packed.size) {
        node = packed.data[i >> 3] >> (7 - (i & 7)) & 1 ? node.right : node.left;
        if (!node.left) {
            data ~= cast(ubyte) node.id;
            node = tree;
        }
    }
    return data;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    auto data = new ubyte[n];
    foreach (ref b; data)
        b = (dice.roll & dice.roll) >> 28;
    const tree = data.plant;
    Code[256] codes;
    codes.fill(tree);
    const packed = data.pack(codes);
    return packed.unpack(tree) == data ? fnv(packed.data) ^ packed.size : 0;
}
