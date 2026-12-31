import 'dart:io';

import 'kit.dart';

int files(int seed, int n) {
  final dice = Dice(seed);
  final file = File('chore.txt');
  file.writeAsStringSync(
    [for (var i = 0; i < n; i++) '${dice.word()}\n'].join(),
  );
  final lines = file.readAsLinesSync();
  file.deleteSync();
  return lines.map((line) => fnv(line.codeUnits)).fold(0, fold);
}
