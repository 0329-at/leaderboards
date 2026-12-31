package jobs

object Sort:
  case class Item(key: Int, id: Int)

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val items = Array.tabulate(n)(Item(dice.roll() >>> 20, _))
    Dice.fold(items.sortWith(_.key < _.key).iterator.map(item => item.id ^ item.key))
