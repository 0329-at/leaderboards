mod jobs

// The left branch stands right behind its tree. A leaf has no right one: 0.
type tree_t = struct {
    num value
    num right
}

type grove_t = struct {
    [tree_t] trees
    num count
}

fn grove_t.plant(*self, num depth, num x):num {
    num at = self.count
    self.count += 1
    self.trees[at].value = x
    self.trees[at].right = 0
    if depth > 0 {
        x = roll(x)
        self.plant(depth - 1, x)
        self.trees[at].right = self.plant(depth - 1, x + 1)
    }
    return at
}

fn grove_t.sum(*self, num at):num {
    var tree = self.trees[at]
    if tree.right == 0 { return tree.value }
    return (self.sum(at + 1) * 31 ^ self.sum(tree.right)) + tree.value
}

fn trees(num seed, num depth, num rounds):num {
    var grove = grove_t{trees: room<tree_t>(tree_t{}, 4 << depth)}
    num kept = grove.plant(depth, seed)
    num total = 0
    for r in 0..rounds {
        // The one before is gone.
        grove.count = 2 << depth
        total = total * 33 + grove.sum(grove.plant(depth, seed + r))
    }
    return total ^ grove.sum(kept)
}
