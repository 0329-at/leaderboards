import 'package:collection/collection.dart';

import 'kit.dart';

int words(int seed, int n) {
  final dice = Dice(seed);
  final counts = <String, int>{};
  for (var i = 0; i < n; i++) {
    counts.update(dice.word(), (count) => count + 1, ifAbsent: () => 1);
  }
  final common = counts.entries.sorted(
    (a, b) => a.value == b.value ? a.key.compareTo(b.key) : b.value - a.value,
  );
  return common
      .take(10)
      .map((entry) => fnv(entry.key.codeUnits) + entry.value)
      .fold(0, fold);
}
