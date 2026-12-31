import 'kit.dart';

abstract class Shape(var int state) {
  int hit(int x);
}

class Adder(super.state) extends Shape {
  @override
  int hit(int x) => (state = state + x & mask) >> 3;
}

class Scaler(super.state) extends Shape {
  @override
  int hit(int x) => (state = (state ^ x) * 31 & mask) >> 5;
}

class Turner(super.state) extends Shape {
  @override
  int hit(int x) => state = (state << 5 | state >> 27) + x & mask;
}

class Counter(super.state) extends Shape {
  @override
  int hit(int x) => (state = state + 1 & mask) * x & mask;
}

class Mixer(super.state) extends Shape {
  @override
  int hit(int x) => (state = (state + x & mask) ^ state >> 7) >> 1;
}

const kinds = [Adder.new, Scaler.new, Turner.new, Counter.new, Mixer.new];

int shapes(int seed, int steps) {
  final dice = Dice(seed);
  final all = [
    for (var i = 0; i < 1024; i++)
      if (dice.roll() case final x) kinds[x % 5](x),
  ];
  var x = dice.x;
  for (var i = 0; i < steps; i++) {
    x = Dice(x).roll() ^ all[x >> 12 & 1023].hit(x);
  }
  for (final shape in all) {
    x = x * 33 + shape.hit(1) & mask;
  }
  return x;
}
