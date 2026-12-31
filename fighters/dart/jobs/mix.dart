import 'kit.dart';

int mix(int x, int steps) {
  for (var i = 0; i < steps; i++) {
    x = (x ^ x >> 13) * 1597334677 & mask;
    x = (x ^ x >> 15) + (i ^ 2654435761) & mask;
  }
  return x;
}
