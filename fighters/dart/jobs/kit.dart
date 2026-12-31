import 'dart:typed_data';

/// Keeps the lowest 32 bits. An int has 64 here.
const mask = 0xFFFFFFFF;

class Dice(var int x) {
  int roll() => x = x * 1664525 + 1013904223 & mask;

  Uint8List bytes(int n) {
    final data = Uint8List(n);
    for (var i = 0; i < n; i++) {
      data[i] = roll() >> 24;
    }
    return data;
  }

  String word() => .fromCharCodes([
    for (var k = 3 + (roll() >> 30); k > 0; k--) 97 + (roll() >> 24 & 15),
  ]);
}

int fnv(List<int> bytes) {
  var h = 2166136261;
  for (final byte in bytes) {
    h = (h ^ byte) * 16777619 & mask;
  }
  return h;
}

int fold(int total, int number) => total * 31 + number & mask;
