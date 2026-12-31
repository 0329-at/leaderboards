module jobs.trees;

import jobs.kit;

@safe:

struct Node {
    uint value;
    Node* left, right;

    uint sum() const {
        return left ? (left.sum * 31 ^ right.sum) + value : value;
    }
}

Node* plant(uint depth, uint x) {
    if (!depth)
        return new Node(x);
    const next = Dice(x).roll;
    return new Node(x, plant(depth - 1, next), plant(depth - 1, next + 1));
}

uint run(uint seed, uint depth, uint rounds) {
    const kept = plant(depth, seed);
    uint total;
    foreach (r; 0 .. rounds)
        total = total * 33 + plant(depth, seed + r).sum;
    return total ^ kept.sum;
}
