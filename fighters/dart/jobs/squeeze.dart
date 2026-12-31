import 'dart:typed_data';

import 'package:collection/collection.dart';

import 'kit.dart';

class Code(final int bits, final int size);

class Node(
  final int count,
  final int id, [
  final Node? left,
  final Node? right,
]);

Node plant(Uint8List data) {
  final counts = List.filled(256, 0);
  for (final byte in data) {
    counts[byte]++;
  }
  final nodes = [
    for (final (id, count) in counts.indexed)
      if (count > 0) Node(count, id),
  ];
  for (var id = 256; nodes.length > 1; id++) {
    nodes.sort((a, b) => a.count == b.count ? b.id - a.id : b.count - a.count);
    final left = nodes.removeLast();
    final right = nodes.removeLast();
    nodes.add(Node(left.count + right.count, id, left, right));
  }
  return nodes.single;
}

Map<int, Code> codes(Node node, [int bits = 0, int size = 0]) => switch (node) {
  Node(:final left?, :final right?) => {
    ...codes(left, bits << 1, size + 1),
    ...codes(right, bits << 1 | 1, size + 1),
  },
  _ => {node.id: Code(bits, size)},
};

(Uint8List, int) pack(Uint8List data, Map<int, Code> table) {
  final out = BytesBuilder();
  var hold = 0;
  var held = 0;
  var total = 0;
  for (final byte in data) {
    final Code(:bits, :size) = table[byte]!;
    hold = hold << size | bits;
    held += size;
    total += size;
    while (held >= 8) {
      held -= 8;
      out.addByte(hold >> held);
    }
  }
  if (held > 0) out.addByte(hold << 8 - held);
  return (out.takeBytes(), total);
}

Uint8List unpack(Uint8List packed, int total, Node tree) {
  final out = BytesBuilder();
  var node = tree;
  for (var i = 0; i < total; i++) {
    node = (packed[i >> 3] >> 7 - (i & 7) & 1 == 1 ? node.right : node.left)!;
    if (node.left == null) {
      out.addByte(node.id);
      node = tree;
    }
  }
  return out.takeBytes();
}

int squeeze(int seed, int n) {
  final dice = Dice(seed);
  final data = Uint8List.fromList([
    for (var i = 0; i < n; i++) (dice.roll() & dice.roll()) >> 28,
  ]);
  final tree = plant(data);
  final (packed, total) = pack(data, codes(tree));
  return unpack(packed, total, tree).equals(data) ? fnv(packed) ^ total : 0;
}
