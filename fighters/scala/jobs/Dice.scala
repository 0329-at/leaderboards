package jobs

final class Dice(var x: Int):
  def roll(): Int =
    x = Dice.next(x)
    x

  def word(): String =
    val text = StringBuilder()
    for _ <- 0 until 3 + (roll() >>> 30) do text += ('a' + (roll() >>> 24 & 15)).toChar
    text.toString

  def bytes(n: Int): Array[Byte] = Array.fill(n)((roll() >>> 24).toByte)

object Dice:
  def next(x: Int): Int = x * 1664525 + 1013904223

  def fnv(data: Array[Byte]): Int =
    var h = 2166136261L.toInt
    var i = 0
    while i < data.length do
      h = (h ^ data(i) & 255) * 16777619
      i += 1
    h

  def fnv(text: String): Int = fnv(text.getBytes)

  def fold(numbers: IterableOnce[Int]): Int = numbers.iterator.foldLeft(0)(_ * 31 + _)
