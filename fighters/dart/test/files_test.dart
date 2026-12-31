import 'package:test/test.dart';

import '../jobs/files.dart';

void main() {
  test('files gives the known answers', () {
    expect(files(1, 20), 0x8540c784);
    expect(files(9, 20), 0x49280aa7);
    expect(files(2026, 20), 0xf8275eee);
  });
}
