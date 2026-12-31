package jobs

object Regex:
  val PATTERN = raw"[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)".r
  val ENDS = Vector("com", "org", "net")

  def piece(dice: Dice): String =
    val kind = dice.roll() >>> 30
    val name = dice.word()
    val number = if kind == 0 || kind == 2 then s"${dice.roll() >>> 20 & 255}" else ""
    if kind == 3 then name
    else s"$name$number@${dice.word()}.${if kind == 2 then "xyz" else ENDS(Integer.remainderUnsigned(dice.roll(), 3))}"

  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val letter = Seq.fill(n)(piece(dice)).mkString(" ")
    Dice.fold(PATTERN.findAllMatchIn(letter).map(_.end))
