///|
fn sheet(d : Dice, terms : UInt32) -> String {
  let signs : FixedArray[Char] = ['+', '-', '*', '/']
  let text = StringBuilder()
  let mut open = 0
  for i in 0U..<terms {
    if i > 0 {
      text.write_string(
        " \{signs[((d.roll() >> 28) & 3).reinterpret_as_int()]} ",
      )
    }
    if d.roll() >> 30 == 0 && open < 8 {
      text.write_char('(')
      open += 1
    }
    let value = d.roll()
    text.write_string(
      if value >> 28 == 0 {
        "x"
      } else {
        "\{(value >> 8) & 65535}"
      },
    )
    if d.roll() >> 30 == 0 && open > 0 {
      text.write_char(')')
      open -= 1
    }
  }
  text.write_string(")".repeat(open))
  text.to_string()
}

///|
priv suberror DivisionByZero

///|
priv struct Parser {
  mut rest : StringView
  x : UInt32
}

///|
fn Parser::skip_blanks(self : Parser) -> Unit {
  while self.rest is [' ', .. rest] {
    self.rest = rest
  }
}

///|
fn Parser::factor(self : Parser) -> UInt32 raise DivisionByZero {
  self.skip_blanks()
  match self.rest {
    ['x', .. rest] => {
      self.rest = rest
      self.x
    }
    ['(', .. rest] => {
      self.rest = rest
      let value = self.expression()
      if self.rest is [')', .. rest] {
        self.rest = rest
      }
      value
    }
    _ => {
      let mut value = 0U
      while self.rest is ['0'..<='9' as c, .. rest] {
        value = value * 10 + (c.to_uint() - 48)
        self.rest = rest
      }
      value
    }
  }
}

///|
fn Parser::term(self : Parser) -> UInt32 raise DivisionByZero {
  let mut value = self.factor()
  self.skip_blanks()
  while self.rest is ['*' | '/' as sign, .. rest] {
    self.rest = rest
    let by = self.factor()
    guard sign == '*' || by != 0 else { raise DivisionByZero }
    value = if sign == '*' { value * by } else { value / by }
    self.skip_blanks()
  }
  value
}

///|
fn Parser::expression(self : Parser) -> UInt32 raise DivisionByZero {
  let mut value = self.term()
  while self.rest is ['+' | '-' as sign, .. rest] {
    self.rest = rest
    let by = self.term()
    value = if sign == '+' { value + by } else { value - by }
  }
  value
}

///|
pub fn parse(seed : UInt32, terms : UInt32, rounds : UInt32) -> UInt32 {
  let text = sheet({ x: seed, }, terms)
  let mut total = 0U
  for r in 0U..<rounds {
    let value = Parser::{ rest: text, x: seed + r, }.expression() catch {
      DivisionByZero => 57005
    }
    total = total * 33 + value
  }
  total
}
