package jobs

import scala.collection.mutable.{ArrayBuilder, PriorityQueue}

object Squeeze:
  enum Tree(val count: Int, val id: Int):
    case Leaf(n: Int, byte: Int) extends Tree(n, byte)
    case Fork(n: Int, number: Int, left: Tree, right: Tree) extends Tree(n, number)

  import Tree.*

  case class Code(bits: Int, size: Int)

  case class Packed(data: Array[Byte], total: Int)

  def plant(data: Array[Byte]): Tree =
    val counts = new Array[Int](256)
    for b <- data do counts(b & 255) += 1
    val leaves = for (n, byte) <- counts.zipWithIndex if n > 0 yield Leaf(n, byte)
    val open = PriorityQueue.from[Tree](leaves)(using Ordering.by[Tree, (Int, Int)](t => (t.count, t.id)).reverse)
    var id = 256
    while open.size > 1 do
      val left = open.dequeue()
      val right = open.dequeue()
      open += Fork(left.count + right.count, id, left, right)
      id += 1
    open.head

  def codes(tree: Tree, table: Array[Code], bits: Int = 0, size: Int = 0): Unit = tree match
    case Leaf(_, byte) => table(byte) = Code(bits, size)
    case Fork(_, _, left, right) =>
      codes(left, table, bits << 1, size + 1)
      codes(right, table, bits << 1 | 1, size + 1)

  def pack(data: Array[Byte], table: Array[Code]): Packed =
    val out = ArrayBuilder.ofByte()
    var hold, held, total = 0
    for b <- data do
      val code = table(b & 255)
      hold = hold << code.size | code.bits
      held += code.size
      total += code.size
      while held >= 8 do
        held -= 8
        out += (hold >>> held).toByte
    if held > 0 then out += (hold << 8 - held).toByte
    Packed(out.result(), total)

  def unpack(packed: Packed, root: Tree): Array[Byte] =
    val out = ArrayBuilder.ofByte()
    var tree = root
    for i <- 0 until packed.total do
      val Fork(_, _, left, right) = tree: @unchecked
      (if (packed.data(i >> 3) >> 7 - (i & 7) & 1) == 1 then right else left) match
        case Leaf(_, byte) =>
          out += byte.toByte
          tree = root
        case fork => tree = fork
    out.result()

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val data = Array.fill(n)(((dice.roll() & dice.roll()) >>> 28).toByte)
    val tree = plant(data)
    val table = new Array[Code](256)
    codes(tree, table)
    val packed = pack(data, table)
    if unpack(packed, tree).sameElements(data) then Dice.fnv(packed.data) ^ packed.total else 0
