module jobs.snapshots;

import jobs.kit;

@safe:

struct Node {
    uint key;
    immutable(Node)* left, right;
}

/// Returns a new tree and leaves the old one as it was.
immutable(Node)* insert(immutable Node* node, uint key) {
    if (!node)
        return new immutable Node(key);
    if (key < node.key)
        return new immutable Node(node.key, node.left.insert(key), node.right);
    if (key > node.key)
        return new immutable Node(node.key, node.left, node.right.insert(key));
    return node;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    auto versions = new immutable(Node)*[n];
    immutable(Node)* tree;
    foreach (ref version_; versions)
        version_ = tree = tree.insert(dice.roll >> 12);
    uint total;
    foreach (_; 0 .. n) {
        tree = versions[dice.roll % n];
        const key = dice.roll >> 12;
        uint last;
        while (tree && last != key) {
            last = tree.key;
            tree = key < last ? tree.left : tree.right;
        }
        total = total * 31 + last;
    }
    return total;
}
