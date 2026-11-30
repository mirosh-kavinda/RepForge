import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/theme/rf_tokens.dart';
import 'package:repforge/app/widgets/rf_art.dart';

import '../../helpers/pump_themed.dart';

void main() {
  group('UI-01 illustrations', () {
    test('AC1 every colour in every file is a theme token, and no text', () {
      for (final art in RfArtwork.values) {
        final svg = File(art.asset).readAsStringSync();
        expect(svg, isNot(contains('<text')), reason: art.name);
        for (final m in RegExp('#([0-9A-Fa-f]{6})').allMatches(svg)) {
          for (final c in [RfColors.dark, RfColors.light]) {
            expect(
              artToken(c, int.parse(m[1]!, radix: 16)),
              isNotNull,
              reason: '${art.name} ${m[0]}',
            );
          }
        }
      }
    });

    testWidgets('AC1 draws, with nothing for screen readers', (tester) async {
      for (final art in RfArtwork.values) {
        await pumpThemed(tester, RfArt(art, width: 60, height: 60));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: art.name);
        expect(
          tester
              .widget<SvgPicture>(find.byType(SvgPicture))
              .excludeFromSemantics,
          isTrue,
        );
      }
    });
  });
}
