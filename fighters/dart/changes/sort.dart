import 'package:collection/collection.dart';

import 'kit.dart';

int sort(int seed, int n) {
  final dice = Dice(seed);
  final records = [
    for (var id = 0; id < n; id++) (key: dice.roll() >> 20, id: id),
  ];
  mergeSort(
    records,
    compare: (a, b) => a.key == b.key ? b.id - a.id : a.key - b.key,
  );
  return records.map((record) => record.id ^ record.key).fold(0, fold);
}
