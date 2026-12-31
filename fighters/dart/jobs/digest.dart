import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'kit.dart';

int digest(int seed, int n, int rounds) {
  var data = sha256.convert(Dice(seed).bytes(n)).bytes;
  for (var r = 0; r < rounds; r++) {
    data = sha256.convert(data).bytes;
  }
  return ByteData.sublistView(Uint8List.fromList(data)).getUint32(0);
}
