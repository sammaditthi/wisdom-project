import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/domain/entities/study/text_place.dart';

void main() {
  test('a paragraph is read from page.entry, and written the same way', () {
    expect(EntryRef.tryParse('0.6'), const EntryRef(page: 0, entry: 6));
    expect(EntryRef.tryParse('12.10'), const EntryRef(page: 12, entry: 10));
    expect(const EntryRef(page: 12, entry: 10).text, '12.10');
  });

  test('anything else names no paragraph', () {
    for (final text in [
      null,
      '',
      '12',
      '0.6.1',
      '0.6:37',
      '-1.2',
      ' 0.6',
      'page.entry',
      '99999999999999999999.1',
    ]) {
      expect(EntryRef.tryParse(text), isNull, reason: '"$text"');
    }
  });
}
