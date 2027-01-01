import 'package:everstride/core/utils/format_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds thousands separators', () {
    expect(formatThousands(0), '0');
    expect(formatThousands(999), '999');
    expect(formatThousands(3420), '3,420');
    expect(formatThousands(1234567), '1,234,567');
  });
}
