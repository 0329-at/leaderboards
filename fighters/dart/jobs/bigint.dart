import 'kit.dart';

BigInt product(Dice dice, int n) {
  var value = BigInt.one;
  for (var i = 0; i < n; i++) {
    value *= .from(dice.roll() | 1);
  }
  return value;
}

int bigint(int seed, int n, int rounds) {
  final dice = Dice(seed);
  var total = 0;
  for (var r = 0; r < rounds; r++) {
    final a = product(dice, n);
    final b = product(dice, n);
    total = fold(total, fnv('${a * (b + .one)}'.codeUnits));
  }
  return total;
}
