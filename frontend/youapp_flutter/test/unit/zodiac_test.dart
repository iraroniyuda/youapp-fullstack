
import 'package:flutter_test/flutter_test.dart';
import 'package:youapp_flutter/core/utils/zodiac.dart';

void main() {
  test('Virgo & Pig sample', () {
    final d = DateTime(1995, 8, 28);
    expect(westernZodiac(d), 'Virgo');
    expect(chineseZodiac(d), 'Pig');
  });
}
