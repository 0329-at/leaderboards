import 'dart:typed_data';

import 'kit.dart';

int sieve(int seed, int n) {
  final top = n + seed % 1000;
  final crossed = Uint8List(top + 1);
  var total = 0;
  for (var i = 2; i <= top; i++) {
    if (crossed[i] == 1) continue;
    total = fold(total, 'i');
    for (var k = i * i; k <= top; k += i) {
      crossed[k] = 1;
    }
  }
  return total;
}
