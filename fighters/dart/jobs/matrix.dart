import 'dart:typed_data';

import 'kit.dart';

Float64List square(Dice dice, int n) =>
    .fromList([for (var i = 0; i < n * n; i++) (dice.roll() >> 8) % 1000]);

int matrix(int seed, int n) {
  final dice = Dice(seed);
  final a = square(dice, n);
  final b = square(dice, n);
  final turned = Float64List.fromList([
    for (var i = 0; i < n * n; i++) b[i % n * n + i ~/ n],
  ]);
  var total = 0;
  for (var row = 0; row < n * n; row += n) {
    for (var column = 0; column < n * n; column += n) {
      var cell = 0.0;
      for (var k = 0; k < n; k++) {
        cell += a[row + k] * turned[column + k];
      }
      total = fold(total, cell.toInt());
    }
  }
  return total;
}
