package jobs

object Trees:
  enum Tree:
    case Leaf(value: Int)
    case Node(value: Int, left: Tree, right: Tree)

    def sum: Int = this match
      case Leaf(value) => value
      case Node(value, left, right) => (left.sum * 31 ^ right.sum) + value

  def grow(depth: Int, x: Int): Tree =
    if depth == 0 then Tree.Leaf(x)
    else Tree.Node(x, grow(depth - 1, Dice.next(x)), grow(depth - 1, Dice.next(x) + 1))

  def run(seed: Int, depth: Int, rounds: Int): Int =
    val kept = grow(depth, seed)
    var total = 0
    for r <- 0 until rounds do total = total * 33 + grow(depth, seed + r).sum
    total ^ kept.sum
