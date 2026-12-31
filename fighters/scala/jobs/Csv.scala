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
      writer.writeRow(Seq(city, note, dice.roll() >>> 20))
    out.toString

  def run(seed: Int, n: Int): Int =
    val rows = CSVReader.open(StringReader(table(Dice(seed), n))).allWithHeaders()
    val sums = rows.groupMapReduce(_("city"))(row => row("amount").toInt + row("note").length)(_ + _)
    Dice.fold(CITIES.map(sums.getOrElse(_, 0)))
