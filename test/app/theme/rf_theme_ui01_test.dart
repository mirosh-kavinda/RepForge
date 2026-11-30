import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/theme/rf_theme.dart';
import 'package:repforge/app/theme/rf_tokens.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final b in Brightness.values) {
    test('UI-01 AC10 text buttons are AA and fields are boxes, ${b.name}', () {
      final theme = rfTheme(b);
      final c = theme.extension<RfColors>()!;
      final ink = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;
      expect(contrast(ink, c.bg), greaterThanOrEqualTo(4.5));
      expect(contrast(ink, c.surface), greaterThanOrEqualTo(4.5));
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.border, isA<OutlineInputBorder>());
    });
  }
}
