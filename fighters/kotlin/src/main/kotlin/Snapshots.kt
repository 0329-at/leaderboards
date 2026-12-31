data class Version(val key: Int, val left: Version? = null, val right: Version? = null)

/** Returns a new tree and leaves the old one as it was. */
fun insert(tree: Version?, key: Int): Version = when {
    tree == null -> Version(key)
    key < tree.key -> tree.copy(left = insert(tree.left, key))
    key > tree.key -> tree.copy(right = insert(tree.right, key))
    else -> tree
}

fun snapshots(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    var tree: Version? = null
    val versions = List(n) { insert(tree, (dice.roll() shr 12).toInt()).also { tree = it } }
    var total = 0u
    repeat(n) {
        var node: Version? = versions[(dice.roll() % n.toUInt()).toInt()]
        val key = (dice.roll() shr 12).toInt()
        var last = 0
        while (node != null && last != key) {
            last = node.key
            node = if (key < last) node.left else node.right
        }
        total = total * 31u + last.toUInt()
    }
    return total
}
