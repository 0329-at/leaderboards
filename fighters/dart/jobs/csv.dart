import 'package:csv/csv.dart';

import 'kit.dart';

const cities = ['cairo', 'lima', 'oslo', 'tokyo'];

List<Object> row(Dice dice) {
  final city = cities[dice.roll() >> 30];
  final quoted = dice.roll() >> 31 == 1;
  var note = dice.word();
  if (quoted) note += ', "${dice.word()}"';
  return [city, note, dice.roll() >> 20];
}

int csv(int seed, int n) {
  final dice = Dice(seed);
  final codec = Csv();
  final text = codec.encode([
    ['city', 'note', 'amount'],
    for (var i = 0; i < n; i++) row(dice),
  ]);
  final sums = {for (final city in cities) city: 0};
  for (final [String city, String note, String amount]
      in codec.decode(text).skip(1)) {
    sums[city] = sums[city]! + int.parse(amount) + note.length;
  }
  return sums.values.fold(0, fold);
}
