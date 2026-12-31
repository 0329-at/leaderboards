import 'kit.dart';

int words(int seed, int n) {
  final dice = Dice(seed);
  final counts = <String, int>{};
  for (var i = 0; i < n; i++) {
    counts.update(dice.word(), (count) => count + 1, ifAbsent: () => 1);
  }
  var total = 0;
  for (final MapEntry(key: word, value: count) in counts.entries) {
    total += fnv(word.codeUnits) * count * count;
  }
  return total & mask ^ counts.length;
}
