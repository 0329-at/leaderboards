mod jobs

type node_t = struct {
    num key
    num left
    num right
}

fn snapshots(num dice, num n, num _):num {
    // Every version is a number: where its root is. 0 is the empty tree.
    var nodes = blank<node_t>(n * 40)
    nodes[0] = node_t{}
    num used = 1
    var versions = list<num>(0, n + 1)
    for i in 0..n {
        num key = dice.roll() >> 12
        // The nodes on the way to the key are copied, one behind the other. All others are shared.
        num old = versions[i]
        versions[i + 1] = used
        for old > 0 && nodes[old].key != key {
            var node = nodes[old]
            if key < node.key {
                old = node.left
                node.left = used + 1
            } else {
                old = node.right
                node.right = used + 1
            }
            nodes[used] = node
            used += 1
        }
        nodes[used] = nodes[old]
        nodes[used].key = key
        used += 1
    }
    num total = 0
    for i in 0..n {
        num at = versions[dice.roll() % n + 1]
        num key = dice.roll() >> 12
        num last = 0
        for at > 0 && last != key {
            var node = nodes[at]
            last = node.key
            num left = node.left
            num right = node.right
            at = key < last ? left : right
        }
        total = fold(total, last)
    }
    return total
}
