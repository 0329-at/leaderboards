import 'package:csv/csv.dart';

import 'kit.dart';

const cities = ['cairo', 'lima', 'oslo', 'tokyo'];

List<Object> row(Dice dice) {
  final city = cities[dice.roll() >> 30];
  final quoted = dice.roll() >> 31 == 1;
  var note = dice.word();
  if (quoted) note += ', "${dice.word()}"';
  final amount = dice.roll() >> 20;
  return [city, note, dice.roll() >> 29 == 0 ? 'n/a' : amount];
}

int csv(int seed, int n) {
  final dice = Dice(seed);
  final codec = Csv();
  final text = codec.encode([
    ['city', 'note', 'amount'],
    for (var i = 0; i < n; i++) row(dice),
  ]);
  final sums = {for (final city in cities) city: 0};
  final bad = <int>[];
  for (final (i, [String city, String note, String amount])
      in codec.decode(text).indexed.skip(1)) {
    if (amount == 'n/a') {
      bad.add(i);
    } else {
      sums[city] = sums[city]! + int.parse(amount) + note.length;
    }
  }
  return sums.values.followedBy(bad).fold(0, fold);
}
