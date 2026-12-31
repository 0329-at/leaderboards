import 'dart:collection';

import 'kit.dart';

final class Entry(final int key, final int value, final int since)
    extends LinkedListEntry<Entry>;

class Cache(final int room) {
  final entries = <int, Entry>{};
  final order = LinkedList<Entry>();

  int? get(int key, int now) {
    final entry = entries[key];
    if (entry == null) return null;
    entry.unlink();
    if (now - entry.since >= room) {
      entries.remove(key);
      return null;
    }
    order.add(entry);
    return entry.value;
  }

  void put(int key, int value, int now) {
    if (entries.length == room) entries.remove((order.first..unlink()).key);
    order.add(entries[key] = Entry(key, value, now));
  }
}

int lru(int seed, int room, int steps) {
  final dice = Dice(seed);
  final cache = Cache(room);
  var total = 0;
  for (var i = 0; i < steps; i++) {
    final x = dice.roll();
    final key = (x >> 8) % (room * 2);
    final value = cache.get(key, i);
    if (value == null) cache.put(key, x, i);
    total = fold(total, value ?? 1);
  }
  return total;
}
