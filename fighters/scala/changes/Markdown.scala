package jobs

object Markdown:
  def phrase(dice: Dice): String =
    val length = 3 + (dice.roll() >>> 29)
    Seq.fill(length)(dice.roll() >>> 28 match
      case 0 => s"**${dice.word()}**"
      case 1 => s"`${dice.word()}`"
      case 2 => "<"
      case 3 => "&"
      case _ => dice.word()
    ).mkString(" ")

  def row(dice: Dice): String =
    val cells = 2 + (dice.roll() >>> 31)
    Seq.fill(cells)(phrase(dice)).mkString("| ", " | ", " |")

  def document(dice: Dice, blocks: Int): String =
    Seq.fill(blocks)(dice.roll() >>> 29 match
      case 0 => "#" * (1 + (dice.roll() >>> 30) % 3) + " " + phrase(dice)
      case 1 | 2 | 3 => "- " + phrase(dice)
      case 4 => ""
      case 5 => row(dice)
      case _ => phrase(dice)
    ).mkString("\n")

  def html(text: String): String =
    val out = StringBuilder()
    var bold, code = false
    var i = 0
    while i < text.length do
      text(i) match
        case '*' if text.startsWith("**", i) =>
          bold = !bold
          out ++= (if bold then "<b>" else "</b>")
          i += 1
        case '`' =>
          code = !code
          out ++= (if code then "<code>" else "</code>")
        case '<' => out ++= "&lt;"
        case '&' => out ++= "&amp;"
        case c => out += c
      i += 1
    out.toString

  def render(text: String): String =
    val out = StringBuilder()
    var inside = ""
    for line <- text.split("\n", -1) do
      val around = if line.startsWith("- ") then "ul" else if line.startsWith("| ") then "table" else ""
      if around != inside then
        if inside.nonEmpty then out ++= s"</$inside>\n"
        if around.nonEmpty then out ++= s"<$around>\n"
        inside = around
      if around == "ul" then out ++= s"<li>${html(line.drop(2))}</li>\n"
      else if around == "table" then
        val cells = line.stripPrefix("| ").stripSuffix(" |").split(raw" \| ")
        out ++= cells.map(cell => s"<td>${html(cell)}</td>").mkString("<tr>", "", "</tr>\n")
      else if line.startsWith("#") then
        val level = line.indexOf(' ')
        out ++= s"<h$level>${html(line.drop(level + 1))}</h$level>\n"
      else if line.nonEmpty then out ++= s"<p>${html(line)}</p>\n"
    if inside.nonEmpty then out ++= s"</$inside>\n"
    out.toString

  def run(seed: Int, blocks: Int): Int = Dice.fnv(render(document(Dice(seed), blocks)))
