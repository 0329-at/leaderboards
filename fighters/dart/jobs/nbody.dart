import 'dart:math';

import 'kit.dart';

const sun = 4 * pi * pi;

class Body(var double x, var double z, var double vy, final double mass) {
  double y = 0, vx = 0, vz = 0;
}

int nbody(int seed, int steps) {
  final dice = Dice(seed);
  final bodies = [Body(0, 0, 0, sun)];
  for (var i = 1; i < 5; i++) {
    final far = 3 * i + (dice.roll() >> 24) / 256;
    bodies.add(Body(far, far / 16, sqrt(sun / far), sun / (1000 * i)));
  }
  for (var step = 0; step < steps; step++) {
    for (var i = 0; i < bodies.length; i++) {
      final a = bodies[i];
      for (var j = i + 1; j < bodies.length; j++) {
        final b = bodies[j];
        final x = a.x - b.x;
        final y = a.y - b.y;
        final z = a.z - b.z;
        final near = x * x + y * y + z * z;
        final pull = 0.01 / (near * sqrt(near));
        a.vx -= x * b.mass * pull;
        a.vy -= y * b.mass * pull;
        a.vz -= z * b.mass * pull;
        b.vx += x * a.mass * pull;
        b.vy += y * a.mass * pull;
        b.vz += z * a.mass * pull;
      }
    }
    for (final b in bodies) {
      b.x += b.vx * 0.01;
      b.y += b.vy * 0.01;
      b.z += b.vz * 0.01;
    }
  }
  var energy = 0.0;
  for (final (i, a) in bodies.indexed) {
    energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2;
    for (final b in bodies.skip(i + 1)) {
      final x = a.x - b.x;
      final y = a.y - b.y;
      final z = a.z - b.z;
      energy -= a.mass * b.mass / sqrt(x * x + y * y + z * z);
    }
  }
  return (energy.abs() * 1e7).round();
}
