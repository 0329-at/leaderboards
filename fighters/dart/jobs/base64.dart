import 'dart:convert';

import 'package:collection/collection.dart';

import 'kit.dart';

int base64(int seed, int n) {
  final data = Dice(seed).bytes(n);
  final text = base64Encode(data);
  return base64Decode(text).equals(data) ? fnv(text.codeUnits) : 0;
}
