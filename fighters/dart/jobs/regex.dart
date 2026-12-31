import 'kit.dart';

final pattern = RegExp(r'[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)');

String piece(Dice dice) {
  final kind = dice.roll() >> 30;
  var text = dice.word();
  if (kind.isEven) text += '${dice.roll() >> 20 & 255}';
  if (kind < 3)
    text +=
        '@${dice.word()}.${kind == 2 ? 'xyz' : ['com', 'org', 'net'][dice.roll() % 3]}';
  return text;
}

int regex(int seed, int n) {
  final dice = Dice(seed);
  final text = [for (var i = 0; i < n; i++) piece(dice)].join(' ');
  return pattern
      .allMatches(text)
      .map((match) => match.start + match[0]!.length)
      .fold(0, fold);
}
