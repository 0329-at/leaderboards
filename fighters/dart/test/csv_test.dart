import 'package:test/test.dart';

import '../jobs/csv.dart';

void main() {
  test('csv gives the known answers', () {
    expect(csv(1, 20), 0x1ab336bb);
    expect(csv(9, 20), 0x0bbafe57);
    expect(csv(2026, 20), 0x17b9509d);
  });
}
