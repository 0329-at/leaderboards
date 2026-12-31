import 'package:test/test.dart';

import '../jobs/markdown.dart';

void main() {
  test('markdown gives the known answers', () {
    expect(markdown(1, 40), 0xadd0e289);
    expect(markdown(9, 40), 0xcea4829b);
    expect(markdown(2026, 40), 0x2030048c);
  });
}
