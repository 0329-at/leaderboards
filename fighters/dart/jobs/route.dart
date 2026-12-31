import 'package:collection/collection.dart';

import 'kit.dart';

int route(int seed, int n) {
  final dice = Dice(seed);
  final roads = [
    for (var i = 0; i < n; i++)
      [
        for (var k = 0; k < 4; k++)
          (to: dice.roll() % n, cost: 1 + (dice.roll() >> 24)),
        (to: (i + 1) % n, cost: 200),
      ],
  ];
  final best = List.filled(n, mask);
  final queue = PriorityQueue<({int far, int at})>((a, b) => a.far - b.far);
  best[0] = 0;
  queue.add((far: 0, at: 0));
  while (queue.isNotEmpty) {
    final (:far, :at) = queue.removeFirst();
    if (far > best[at]) continue;
    for (final (:to, :cost) in roads[at]) {
      if (far + cost < best[to]) {
        best[to] = far + cost;
        queue.add((far: far + cost, at: to));
      }
    }
  }
  return best.fold(0, fold);
}
