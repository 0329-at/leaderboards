import 'package:test/test.dart';

import '../jobs/matrix.dart';

void main() {
  test('matrix gives the known answers', () {
    expect(matrix(1, 8), 0x1937b450);
    expect(matrix(9, 8), 0x3716b440);
    expect(matrix(2026, 8), 0x26c7cb53);
  });
}
