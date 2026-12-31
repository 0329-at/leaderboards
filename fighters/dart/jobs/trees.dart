import 'kit.dart';

class Tree(final int value, [final Tree? left, final Tree? right]);

Tree grow(int depth, int value) {
  if (depth == 0) return Tree(value);
  final x = Dice(value).roll();
  return Tree(value, grow(depth - 1, x), grow(depth - 1, x + 1 & mask));
}

int sum(Tree tree) => switch (tree) {
  Tree(:final value, :final left?, :final right?) =>
    (sum(left) * 31 & mask ^ sum(right)) + value & mask,
  _ => tree.value,
};

int trees(int seed, int depth, int rounds) {
  final kept = grow(depth, seed);
  var total = 0;
  for (var r = 0; r < rounds; r++) {
    total = total * 33 + sum(grow(depth, seed + r & mask)) & mask;
  }
  return total ^ sum(kept);
}
