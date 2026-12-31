fun phrase(dice: Dice) = List(3 + (dice.roll() shr 29).toInt()) {
    when (dice.roll() shr 28) {
        0u -> "**${dice.word()}**"
        1u -> "`${dice.word()}`"
        2u -> "<"
        3u -> "&"
        else -> dice.word()
    }
}.joinToString(" ")

fun document(dice: Dice, blocks: Int) = List(blocks) {
    when (dice.roll() shr 29) {
        0u -> "#".repeat(1 + (dice.roll() shr 30).toInt() % 3) + " " + phrase(dice)
        1u, 2u, 3u -> "- " + phrase(dice)
        4u -> ""
        5u -> List(2 + (dice.roll() shr 31).toInt()) { phrase(dice) }.joinToString(" | ", "| ", " |")
        else -> phrase(dice)
    }
}.joinToString("\n")

fun spans(text: String) = buildString {
    var bold = false
    var code = false
    var i = 0
    while (i < text.length) {
        val c = text[i]
        when {
            text.startsWith("**", i) -> {
                bold = !bold
                append(if (bold) "<b>" else "</b>")
                i++
            }
            c == '`' -> {
                code = !code
                append(if (code) "<code>" else "</code>")
            }
            c == '<' -> append("&lt;")
            c == '&' -> append("&amp;")
            else -> append(c)
        }
        i++
    }
}

fun render(text: String) = buildString {
    var inside = ""
    for (line in text.lineSequence()) {
        val around = if (line.startsWith("- ")) "ul" else if (line.startsWith("| ")) "table" else ""
        if (around != inside) {
            if (inside != "") append("</$inside>\n")
            if (around != "") append("<$around>\n")
            inside = around
        }
        if (around == "ul") {
            append("<li>${spans(line.drop(2))}</li>\n")
        } else if (around == "table") {
            append(line.drop(2).dropLast(2).split(" | ").joinToString("", "<tr>", "</tr>\n") { "<td>${spans(it)}</td>" })
        } else if (line.startsWith("#")) {
            val level = line.indexOf(' ')
            append("<h$level>${spans(line.drop(level + 1))}</h$level>\n")
        } else if (line.isNotEmpty()) {
            append("<p>${spans(line)}</p>\n")
        }
    }
    if (inside != "") append("</$inside>\n")
}

fun markdown(seed: UInt, blocks: Int) = fnv(render(document(Dice(seed), blocks)))
