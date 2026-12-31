from .kit import Dice, fnv


def phrase(dice: Dice) -> str:
    parts = []
    for _ in range(3 + (dice.roll() >> 29)):
        dress = dice.roll() >> 28
        if dress == 0:
            parts.append(f"**{dice.word()}**")
        elif dress == 1:
            parts.append(f"`{dice.word()}`")
        elif dress < 4:
            parts.append("<&"[dress - 2])
        else:
            parts.append(dice.word())
    return " ".join(parts)


def document(dice: Dice, blocks: int) -> str:
    lines = []
    for _ in range(blocks):
        kind = dice.roll() >> 29
        if kind == 0:
            lines.append("#" * (1 + (dice.roll() >> 30) % 3) + " " + phrase(dice))
        elif kind < 4:
            lines.append("- " + phrase(dice))
        else:
            lines.append("" if kind == 4 else phrase(dice))
    return "\n".join(lines)


def inline(text: str) -> str:
    out, bold, code, at = [], False, False, 0
    while at < len(text):
        c = text[at]
        if text.startswith("**", at):
            bold = not bold
            out.append("<b>" if bold else "</b>")
            at += 1
        elif c == "`":
            code = not code
            out.append("<code>" if code else "</code>")
        elif c == "<":
            out.append("&lt;")
        elif c == "&":
            out.append("&amp;")
        else:
            out.append(c)
        at += 1
    return "".join(out)


def render(text: str) -> str:
    out, listed = [], False
    for line in text.split("\n"):
        item = line.startswith("- ")
        if item != listed:
            out.append("<ul>\n" if item else "</ul>\n")
            listed = item
        if item:
            out.append(f"<li>{inline(line[2:])}</li>\n")
        elif line.startswith("#"):
            level = line.index(" ")
            out.append(f"<h{level}>{inline(line[level + 1:])}</h{level}>\n")
        elif line:
            out.append(f"<p>{inline(line)}</p>\n")
    if listed:
        out.append("</ul>\n")
    return "".join(out)


def run(seed: int, blocks: int) -> int:
    return fnv(render(document(Dice(seed), blocks)).encode())
