use super::kit::Dice;

fn sheet(dice: &mut Dice, terms: u32) -> String {
    let (mut text, mut open) = (String::new(), 0);
    for i in 0..terms {
        if i > 0 {
            text.push_str([" + ", " - ", " * ", " / "][(dice.roll() >> 28 & 3) as usize]);
        }
        if dice.roll() >> 30 == 0 && open < 8 {
            text.push('(');
            open += 1;
        }
        let value = dice.roll();
        if value >> 28 == 0 {
            text.push('x');
        } else {
            text.push_str(&(value >> 8 & 65535).to_string());
        }
        if dice.roll() >> 30 == 0 && open > 0 {
            text.push(')');
            open -= 1;
        }
    }
    text + &")".repeat(open)
}

struct DivisionByZero;

struct Parser<'a> {
    text: &'a [u8],
    at: usize,
    x: u32,
}

impl Parser<'_> {
    /// Skips blanks and returns the next character, or 0 at the end.
    fn peek(&mut self) -> u8 {
        while self.text.get(self.at) == Some(&b' ') {
            self.at += 1;
        }
        self.text.get(self.at).copied().unwrap_or(0)
    }

    fn factor(&mut self) -> Result<u32, DivisionByZero> {
        match self.peek() {
            b'x' => {
                self.at += 1;
                Ok(self.x)
            }
            b'(' => {
                self.at += 1;
                let value = self.expression()?;
                self.peek();
                self.at += 1;
                Ok(value)
            }
            _ => {
                let mut value = 0;
                while let Some(digit @ b'0'..=b'9') = self.text.get(self.at) {
                    value = value * 10 + u32::from(digit - b'0');
                    self.at += 1;
                }
                Ok(value)
            }
        }
    }

    fn term(&mut self) -> Result<u32, DivisionByZero> {
        let mut value = self.factor()?;
        loop {
            match self.peek() {
                b'*' => {
                    self.at += 1;
                    value = value.wrapping_mul(self.factor()?);
                }
                b'/' => {
                    self.at += 1;
                    value = value.checked_div(self.factor()?).ok_or(DivisionByZero)?;
                }
                _ => return Ok(value),
            }
        }
    }

    fn expression(&mut self) -> Result<u32, DivisionByZero> {
        let mut value = self.term()?;
        loop {
            match self.peek() {
                b'+' => {
                    self.at += 1;
                    value = value.wrapping_add(self.term()?);
                }
                b'-' => {
                    self.at += 1;
                    value = value.wrapping_sub(self.term()?);
                }
                _ => return Ok(value),
            }
        }
    }
}

pub fn run(seed: u32, terms: u32, rounds: u32) -> u32 {
    let text = sheet(&mut Dice(seed), terms);
    (0..rounds).fold(0u32, |total, r| {
        let mut parser = Parser {
            text: text.as_bytes(),
            at: 0,
            x: seed.wrapping_add(r),
        };
        total
            .wrapping_mul(33)
            .wrapping_add(parser.expression().unwrap_or(57005))
    })
}
