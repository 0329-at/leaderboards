import 'dart:convert';

import 'kit.dart';

class Person(
  final int id,
  final String name,
  final int score,
  final bool good,
  final List<String> tags,
) {
  factory Person.fromJson(Map<String, dynamic> json) => Person(
    json['id'],
    json['name'],
    json['score'],
    json['good'],
    List.from(json['tags']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'score': score,
    'good': good,
    'tags': tags,
  };
}

List<Person> people(Dice dice, int n) => [
  for (var id = 0; id < n; id++)
    Person(id, dice.word(), dice.roll() >> 12, dice.roll() >> 31 == 1, [
      for (var k = dice.roll() >> 30; k > 0; k--) dice.word(),
    ]),
];

int json(int seed, int n) {
  final text = jsonEncode(people(Dice(seed), n));
  var total = 0;
  for (final item in jsonDecode(text)) {
    final Person(:id, :name, :score, :good, :tags) = .fromJson(item);
    total = fold(total, id + name.length + tags.length + (good ? score : 0));
  }
  return total;
}
