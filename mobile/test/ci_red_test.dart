import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fails on purpose, to prove CI blocks the merge', () {
    expect(true, isFalse);
  });
}
