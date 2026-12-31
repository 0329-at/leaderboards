import 'kit.dart';

class Node(final int key, [final Node? left, final Node? right]);

/// Returns a new tree and leaves the old one as it was.
Node insert(Node? node, int key) {
  if (node == null) return Node(key);
  if (key < node.key) return Node(node.key, insert(node.left, key), node.right);
  if (key > node.key) return Node(node.key, node.left, insert(node.right, key));
  return node;
}

int snapshots(int seed, int n) {
  final dice = Dice(seed);
  Node? tree;
  final versions = [
    for (var i = 0; i < n; i++) tree = insert(tree, dice.roll() >> 12),
  ];
  var total = 0;
  for (var i = 0; i < n; i++) {
    Node? node = versions[dice.roll() % n];
    final key = dice.roll() >> 12;
    var last = 0;
    while (node != null && last != key) {
      last = node.key;
      node = key < last ? node.left : node.right;
    }
    total = fold(total, last);
  }
  return total;
}
