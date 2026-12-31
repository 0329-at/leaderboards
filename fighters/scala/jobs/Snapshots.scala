package jobs

import scala.annotation.tailrec

object Snapshots:
  enum Tree:
    case Leaf
    case Node(key: Int, left: Tree, right: Tree)

    /** Returns a new tree and leaves the old one as it was. */
    def insert(added: Int): Tree = this match
      case Leaf => Node(added, Leaf, Leaf)
      case Node(key, left, right) if added < key => Node(key, left.insert(added), right)
      case Node(key, left, right) if added > key => Node(key, left, right.insert(added))
      case _ => this

    /** The key, or the last one on the way to where it would be. */
    @tailrec final def near(wanted: Int, last: Int = 0): Int = this match
      case Node(key, left, right) if last != wanted => (if wanted < key then left else right).near(wanted, key)
      case _ => last

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val versions = Array.iterate(Tree.Leaf: Tree, n + 1)(_.insert(dice.roll() >>> 12)).tail
    Dice.fold(Iterator.fill(n)(versions(Integer.remainderUnsigned(dice.roll(), n)).near(dice.roll() >>> 12)))
