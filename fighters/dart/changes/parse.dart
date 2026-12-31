import 'kit.dart';

String sheet(Dice dice, int terms) {
  final text = StringBuffer();
  var open = 0;
  for (var i = 0; i < terms; i++) {
    if (i > 0) text.write(' ${'+-*/'[dice.roll() >> 28 & 3]} ');
    if (dice.roll() >> 30 == 0 && open < 8) {
      text.write('(');
      open++;
    }
    final value = dice.roll();
    text.write(value >> 28 == 0 ? 'x' : value >> 8 & 65535);
    if (dice.roll() >> 30 == 0 && open > 0) {
      text.write(')');
      open--;
    }
  }
  return '$text${')' * open}';
}

const space = 0x20,
    bracket = 0x28,
    star = 0x2A,
    slash = 0x2F,
    plus = 0x2B,
    minus = 0x2D,
    zero = 0x30,
    nine = 0x39,
    letterX = 0x78;

class Parser(final String text, final int x) {
  var at = 0;

  /// The code of the next character, or zero at the end.
  int get char => at < text.length ? text.codeUnitAt(at) : 0;

  int peek() {
    while (char == space) {
      at++;
    }
    return char;
  }

  int factor() {
    switch (peek()) {
      case letterX:
        at++;
        return x;
      case bracket:
        at++;
        final value = expression();
        peek();
        at++;
        return value;
      default:
        var value = 0;
        for (; char >= zero && char <= nine; at++) {
          value = value * 10 + char - zero;
        }
        return value;
    }
  }

  int term() {
    var value = factor();
    while (true) {
      switch (peek()) {
        case star:
          at++;
          value = value * factor() & mask;
        case slash:
          at++;
          value ~/= factor();
        default:
          return value;
      }
    }
  }

  int expression() {
    var value = term();
    while (true) {
      switch (peek()) {
        case plus:
          at++;
          value = value + term() & mask;
        case minus:
          at++;
          value = value - term() & mask;
        default:
          return value;
      }
    }
  }
}

int evaluate(String text, int x) {
  try {
    return Parser(text, x).expression();
  } on UnsupportedError {
    return 57005;
  }
}

int parse(int seed, int terms, int rounds) {
  final text = sheet(Dice(seed), terms);
  var total = 0;
  for (var r = 0; r < rounds; r++) {
    total = total * 33 + evaluate(text, seed + r & mask) & mask;
  }
  return total;
}
