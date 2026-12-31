fun sheet(dice: Dice, terms: Int) = buildString {
    var open = 0
    for (i in 0..<terms) {
        if (i > 0) append(" ${"+-*+"[(dice.roll() shr 28 and 3u).toInt()]} ")
        if (dice.roll() shr 30 == 0u && open < 8) {
            append('(')
            open++
        }
        val value = dice.roll()
        if (value shr 28 == 0u) append('x') else append(value shr 8 and 65535u)
        if (dice.roll() shr 30 == 0u && open > 0) {
            append(')')
            open--
        }
    }
    append(")".repeat(open))
}

class Parser(val text: String, val x: UInt) {
    var at = 0

    /** Skips blanks and returns the next character, or 0 at the end. */
    fun peek(): Char {
        while (at < text.length && text[at] == ' ') at++
        return text.getOrElse(at) { '\u0000' }
    }

    fun factor(): UInt {
        val c = peek()
        if (c == 'x') {
            at++
            return x
        }
        if (c == '(') {
            at++
            return expression().also {
                peek()
                at++
            }
        }
        var value = 0u
        while (at < text.length && text[at].isDigit()) value = value * 10u + text[at++].digitToInt().toUInt()
        return value
    }

    fun term(): UInt {
        var value = factor()
        while (peek() == '*') {
            at++
            value *= factor()
        }
        return value
    }

    fun expression(): UInt {
        var value = term()
        while (true) {
            val c = peek()
            if (c != '+' && c != '-') return value
            at++
            if (c == '+') value += term() else value -= term()
        }
    }
}

fun parse(seed: UInt, terms: Int, rounds: Int): UInt {
    val text = sheet(Dice(seed), terms)
    var total = 0u
    for (r in 0u..<rounds.toUInt()) total = total * 33u + Parser(text, seed + r).expression()
    return total
}
