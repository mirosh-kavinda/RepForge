import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/export/domain/csv.dart';

void main() {
  group('SYN-03 csv', () {
    test('AC6 header, BOM and CRLF rows', () {
      final s = toCsv(
        ['a', 'b'],
        [
          [1, 'x'],
          [2, null],
        ],
      );
      expect(s, '﻿a,b\r\n1,x\r\n2,\r\n');
    });

    test('AC8 no rows: the header only', () {
      expect(toCsv(['a', 'b'], const []), '﻿a,b\r\n');
    });

    test('AC6 commas, quotes and line breaks are quoted', () {
      expect(cell('a,b'), '"a,b"');
      expect(cell('say "hi"'), '"say ""hi"""');
      expect(cell('two\nlines'), '"two\nlines"');
      expect(cell('plain'), 'plain');
    });

    test('AC6 names in any language stay as they are', () {
      expect(cell('Жим лёжа'), 'Жим лёжа');
      expect(cell('ベンチプレス'), 'ベンチプレス');
    });

    test('AC6 decimals use a dot and drop trailing zeros', () {
      expect(cell(100.0), '100');
      expect(cell(102.5), '102.5');
      expect(cell(20.4116566), '20.412');
      expect(cell(-2.5), '-2.5');
      expect(cell(7), '7');
    });

    test('AC6 bools and dates', () {
      expect(cell(true), 'true');
      expect(cell(false), 'false');
      expect(cell(day(DateTime.utc(2026, 11, 27))), '2026-11-27');
      expect(
        cell(DateTime.utc(2026, 11, 27, 9, 5, 3)),
        '2026-11-27T09:05:03.000Z',
      );
      // Local times are written in UTC.
      final local = DateTime(2026, 11, 27, 9);
      expect(cell(local), local.toUtc().toIso8601String());
    });

    test('edge text a spreadsheet would run as a formula is kept as text', () {
      expect(cell('=SUM(A1)'), "'=SUM(A1)");
      expect(cell('+1'), "'+1");
      expect(cell('-x'), "'-x");
      expect(cell('@me'), "'@me");
      expect(cell('=a,b'), '"\'=a,b"');
    });

    test('rounding helpers', () {
      expect(oneDecimal(220.462262), 220.5);
      expect(oneDecimal(null), null);
    });
  });
}
