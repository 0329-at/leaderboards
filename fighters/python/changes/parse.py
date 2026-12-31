from .kit import MASK, Dice


def sheet(seed: int, terms: int) -> str:
    dice, text, depth = Dice(seed), [], 0
    for i in range(terms):
        if i:
            text.append((" + ", " - ", " * ", " / ")[dice.roll() >> 28 & 3])
        if dice.roll() >> 30 == 0 and depth < 8:
            text.append("(")
            depth += 1
        value = dice.roll()
        text.append(str(value >> 8 & 65535) if value >> 28 else "x")
        if dice.roll() >> 30 == 0 and depth:
            text.append(")")
            depth -= 1
    return "".join(text) + ")" * depth


class Parser:
    def __init__(self, text: str, x: int) -> None:
        self.text, self.at, self.x = text, 0, x

    def peek(self) -> str:
        """Skips blanks and returns the next character, or nothing at the end."""
        while self.at < len(self.text) and self.text[self.at] == " ":
            self.at += 1
        return self.text[self.at] if self.at < len(self.text) else ""

    def factor(self) -> int:
        c = self.peek()
        if c == "x":
            self.at += 1
            return self.x
        if c == "(":
            self.at += 1
            value = self.expression()
            self.peek()
            self.at += 1
            return value
        start = self.at
        while self.at < len(self.text) and self.text[self.at].isdigit():
            self.at += 1
        return int(self.text[start:self.at])

    def term(self) -> int:
        value = self.factor()
        while (c := self.peek()) in ("*", "/"):
            self.at += 1
            value = value * self.factor() & MASK if c == "*" else value // self.factor()
        return value

    def expression(self) -> int:
        value = self.term()
        while (c := self.peek()) in ("+", "-"):
            self.at += 1
            value = (value + self.term() if c == "+" else value - self.term()) & MASK
        return value


def run(seed: int, terms: int, rounds: int) -> int:
    text, total = sheet(seed, terms), 0
    for r in range(rounds):
        try:
            value = Parser(text, seed + r & MASK).expression()
        except ZeroDivisionError:
            value = 57005
        total = total * 33 + value & MASK
    return total
