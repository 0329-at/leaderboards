import 'dart:typed_data';

import 'package:collection/collection.dart';

import 'kit.dart';

List<Uint8List> step(List<Uint8List> grid) {
  final size = grid.length;
  return [
    for (final (y, row) in grid.indexed)
      turn(grid[(y - 1) % size], row, grid[(y + 1) % size]),
  ];
}

Uint8List turn(Uint8List above, Uint8List row, Uint8List below) {
  final size = row.length;
  final line = Uint8List(size);
  for (var x = 0; x < size; x++) {
    final left = x > 0 ? x - 1 : size - 1;
    final right = x + 1 < size ? x + 1 : 0;
    final near =
        above[left] +
        above[x] +
        above[right] +
        row[left] +
        row[right] +
        below[left] +
        below[x] +
        below[right];
    line[x] = near == 3 || near == 2 && row[x] == 1 ? 1 : 0;
  }
  return line;
}

int life(int seed, int size, int rounds) {
  final dice = Dice(seed);
  var grid = [
    for (var y = 0; y < size; y++)
      Uint8List.fromList([
        for (var x = 0; x < size; x++) dice.roll() >> 30 == 0 ? 1 : 0,
      ]),
  ];
  for (var r = 0; r < rounds; r++) {
    grid = step(grid);
  }
  return grid.flattened.fold(0, fold);
}
