package jobs

import upickle.default.*

object Json:
  case class Person(id: Int, name: String, score: Int, good: Boolean, tags: Seq[String]) derives ReadWriter

  def person(dice: Dice, id: Int): Person =
    Person(id, dice.word(), dice.roll() >>> 12, dice.roll() >>> 31 == 1, Seq.fill(dice.roll() >>> 30)(dice.word()))

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val people = read[Seq[Person]](write(Seq.tabulate(n)(person(dice, _))))
    Dice.fold(people.map(p => p.id + p.name.length + p.tags.size + (if p.good then p.score else 0)))
