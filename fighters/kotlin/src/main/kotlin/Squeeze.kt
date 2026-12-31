import java.io.ByteArrayOutputStream
import java.util.PriorityQueue

class Node(val count: Int, val id: Int, val left: Node? = null, val right: Node? = null)

class Code(val bits: Int, val size: Int)

class Packed(val data: ByteArray, val total: Int)

fun plant(data: ByteArray): Node {
    val counts = IntArray(256)
    for (byte in data) counts[byte.toUByte().toInt()]++
    val open = PriorityQueue<Node>(compareBy({ it.count }, { it.id }))
    for ((id, count) in counts.withIndex()) if (count > 0) open += Node(count, id)
    var id = 256
    while (open.size > 1) {
        val left = open.remove()
        val right = open.remove()
        open += Node(left.count + right.count, id++, left, right)
    }
    return open.remove()
}

fun codes(node: Node, bits: Int, size: Int, table: Array<Code?>) {
    if (node.left == null || node.right == null) {
        table[node.id] = Code(bits, size)
        return
    }
    codes(node.left, bits shl 1, size + 1, table)
    codes(node.right, bits shl 1 or 1, size + 1, table)
}

fun pack(data: ByteArray, table: Array<Code?>): Packed {
    val out = ByteArrayOutputStream()
    var hold = 0
    var held = 0
    var total = 0
    for (byte in data) {
        val code = table[byte.toUByte().toInt()]!!
        hold = hold shl code.size or code.bits
        held += code.size
        total += code.size
        while (held >= 8) {
            held -= 8
            out.write(hold ushr held)
        }
    }
    if (held > 0) out.write(hold shl 8 - held)
    return Packed(out.toByteArray(), total)
}

fun unpack(packed: Packed, tree: Node): ByteArray {
    val out = ByteArrayOutputStream()
    var node = tree
    for (i in 0..<packed.total) {
        val bit = packed.data[i shr 3].toInt() shr 7 - (i and 7) and 1
        node = (if (bit == 1) node.right else node.left)!!
        if (node.left == null) {
            out.write(node.id)
            node = tree
        }
    }
    return out.toByteArray()
}

fun squeeze(seed: UInt, n: Int): UInt {
    val dice = Dice(seed)
    val data = ByteArray(n) { (dice.roll() and dice.roll() shr 28).toByte() }
    val tree = plant(data)
    val table = arrayOfNulls<Code>(256)
    codes(tree, 0, 0, table)
    val packed = pack(data, table)
    return if (unpack(packed, tree).contentEquals(data)) fnv(packed.data) xor packed.total.toUInt() else 0u
}
