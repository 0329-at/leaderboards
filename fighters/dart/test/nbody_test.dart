import 'package:test/test.dart';

import '../jobs/nbody.dart';

void main() {
  test('nbody gives the known answers', () {
    expect(nbody(1, 10), 0x00347cb1);
    expect(nbody(9, 10), 0x0034cda5);
    expect(nbody(2026, 10), 0x0037d10c);
  });
}
