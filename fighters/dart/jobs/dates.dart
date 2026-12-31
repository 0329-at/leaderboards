import 'kit.dart';

int dates(int seed, int n) {
  final dice = Dice(seed);
  var total = 0;
  for (var i = 0; i < n; i++) {
    final date = DateTime.utc(1970, 1, 1 + dice.roll() % 40000);
    final text = date.toIso8601String().substring(0, 10);
    if (DateTime.parse('${text}T00Z') != date) return 0;
    total = fold(total, fnv('$text ${date.weekday}'.codeUnits));
  }
  return total;
}
