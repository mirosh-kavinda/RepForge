// SYN-03 AC6: plain RFC 4180 CSV that spreadsheets open as UTF-8.

// A calendar date: written as YYYY-MM-DD, not as an instant.
class Day {
  const Day(this.at);

  final DateTime at;
}

Day? day(DateTime? at) => at == null ? null : Day(at);

double? oneDecimal(double? v) => v == null ? null : (v * 10).round() / 10;

String _number(num v) {
  if (v is int) return '$v';
  final s = v.toStringAsFixed(3);
  return s.contains('.')
      ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')
      : s;
}

String _pad(int n, [int width = 2]) => '$n'.padLeft(width, '0');

String cell(Object? v) {
  final s = switch (v) {
    null => '',
    num() => _number(v),
    bool() => '$v',
    Day(:final at) => '${_pad(at.year, 4)}-${_pad(at.month)}-${_pad(at.day)}',
    DateTime() => v.toUtc().toIso8601String(),
    _ => _guard('$v'),
  };
  return s.contains(RegExp('[,"\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

// A spreadsheet would run text starting with these as a formula.
String _guard(String s) => s.startsWith(RegExp('[=+\\-@]')) ? "'$s" : s;

// The BOM makes Excel read the file as UTF-8.
String toCsv(List<String> header, Iterable<List<Object?>> rows) {
  final out = StringBuffer('﻿')
    ..write(header.map(cell).join(','))
    ..write('\r\n');
  for (final r in rows) {
    out
      ..write(r.map(cell).join(','))
      ..write('\r\n');
  }
  return out.toString();
}
