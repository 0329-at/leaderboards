import 'package:test/test.dart';

import '../jobs/squeeze.dart';

void main() {
  test('squeeze gives the known answers', () {
    expect(squeeze(1, 200), 0x49bb9b88);
    expect(squeeze(9, 200), 0x5bc7375a);
    expect(squeeze(2026, 200), 0x42df79ba);
  });
}
