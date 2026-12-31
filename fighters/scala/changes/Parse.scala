package jobs

import scala.util.Try

object Parse:
  def sheet(dice: Dice, terms: Int): String =
    val text = StringBuilder()
    var open = 0
    for i <- 0 until terms do
      if i > 0 then text ++= s" ${"+-*/"(dice.roll() >>> 28 & 3)} "
      if dice.roll() >>> 30 == 0 && open < 8 then
        text += '('
        open += 1
      val value = dice.roll()
      if value >>> 28 == 0 then text += 'x' else text.append(value >>> 8 & 65535)
      if dice.roll() >>> 30 == 0 && open > 0 then
        text += ')'
        open -= 1
    text ++= ")" * open
    text.toString

  final class Parser(text: String, x: Int):
    private var at = 0

    /** Skips blanks and returns the next character, or 0 at the end. */
    private def peek(): Char =
      while at < text.length && text(at) == ' ' do at += 1
      if at < text.length then text(at) else 0

    private def factor(): Int = peek() match
      case 'x' =>
        at += 1
        x
      case '(' =>
        at += 1
        val value = expression()
        peek()
        at += 1
        value
      case _ =>
        var value = 0
        while at < text.length && text(at).isDigit do
          value = value * 10 + text(at) - '0'
          at += 1
        value

    private def term(): Int =
      var value = factor()
      var sign = peek()
      while sign == '*' || sign == '/' do
        at += 1
        value = if sign == '*' then value * factor() else Integer.divideUnsigned(value, factor())
        sign = peek()
      value

    def expression(): Int =
      var value = term()
      var sign = peek()
      while sign == '+' || sign == '-' do
        at += 1
        if sign == '+' then value += term() else value -= term()
        sign = peek()
      value

  def run(seed: Int, terms: Int, rounds: Int): Int =
    val text = sheet(Dice(seed), terms)
    var total = 0
    for r <- 0 until rounds do total = total * 33 + Try(Parser(text, seed + r).expression()).getOrElse(57005)
    total
