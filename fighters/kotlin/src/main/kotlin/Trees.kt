class Tree(depth: Int, val value: UInt) {
    val left: Tree? = if (depth > 0) Tree(depth - 1, next(value)) else null
    val right: Tree? = if (depth > 0) Tree(depth - 1, next(value) + 1u) else null

    fun sum(): UInt = if (left == null || right == null) value else (left.sum() * 31u xor right.sum()) + value
}

fun trees(seed: UInt, depth: Int, rounds: Int): UInt {
    val kept = Tree(depth, seed)
    var total = 0u
    for (r in 0u..<rounds.toUInt()) total = total * 33u + Tree(depth, seed + r).sum()
    return total xor kept.sum()
}
