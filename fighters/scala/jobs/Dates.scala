package jobs

import java.time.LocalDate

object Dates:
  def run(seed: Int, n: Int): Int =
    val dice = Dice(seed)
    val dates = Seq.fill(n)(LocalDate.ofEpochDay(Integer.remainderUnsigned(dice.roll(), 40000)))
    if dates.exists(date => LocalDate.parse(date.toString) != date) then 0
    else Dice.fold(dates.map(date => Dice.fnv(s"$date ${date.getDayOfWeek.getValue}")))
