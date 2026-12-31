package jobs

import com.github.tototoshi.csv.{CSVReader, CSVWriter}
import java.io.{StringReader, StringWriter}

object Csv:
  val CITIES = Vector("cairo", "lima", "oslo", "tokyo")

  def table(dice: Dice, n: Int): String =
    val out = StringWriter()
    val writer = CSVWriter.open(out)
    writer.writeRow(Seq("city", "note", "amount"))
    for _ <- 0 until n do
      val city = CITIES(dice.roll() >>> 30)
      val quoted = dice.roll() >>> 31 == 1
      val word = dice.word()
      val note = if quoted then s"""$word, "${dice.word()}"""" else word
      val amount = dice.roll() >>> 20
      writer.writeRow(Seq(city, note, if dice.roll() >>> 29 == 0 then "n/a" else amount))
    out.toString

  def run(seed: Int, n: Int): Int =
    val rows = CSVReader.open(StringReader(table(Dice(seed), n))).allWithHeaders()
    val (bad, good) = rows.zipWithIndex.partition((row, _) => row("amount") == "n/a")
    val sums = good.map(_._1).groupMapReduce(_("city"))(row => row("amount").toInt + row("note").length)(_ + _)
    Dice.fold(CITIES.map(sums.getOrElse(_, 0)) ++ bad.map(_._2 + 1))
