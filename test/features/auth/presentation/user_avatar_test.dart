import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/images/image_caches.dart';
import 'package:repforge/features/auth/data/providers.dart';
import 'package:repforge/features/auth/domain/account_preferences.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';
import 'package:repforge/features/auth/presentation/account_screen.dart';
import 'package:repforge/features/auth/presentation/account_section.dart';
import 'package:repforge/features/auth/presentation/user_avatar.dart';

import '../../../helpers/app_overrides.dart';
import '../../../helpers/pump_themed.dart';
import '../fake_account_preferences_store.dart';
import '../fake_auth_repository.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

const _user = AuthUser(
  uid: 'u',
  kind: AuthKind.account,
  providers: {SignInProvider.google},
  displayName: 'Ada Lovelace',
  photoUrl: 'https://x/p.png',
);

void main() {
  group('IMG-01 account photo', () {
    Future<List<String>> pump(
      WidgetTester tester, {
      bool show = true,
      bool broken = false,
    }) async {
      final asked = <String>[];
      await pumpThemed(
        tester,
        UserAvatar(user: _user, showPhoto: show),
        overrides: [
          accountImageProvider.overrideWithValue((url) {
            asked.add(url);
            return MemoryImage(broken ? _png.sublist(0, 10) : _png);
          }),
        ],
      );
      return asked;
    }

    testWidgets('AC3 the photo comes from the account cache', (tester) async {
      expect((await pump(tester)).toSet(), {'https://x/p.png'});
    });

    testWidgets('AC5 a photo that fails leaves the initials, no error', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await pump(tester, broken: true);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.text('AL'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('edge photo off: it is never asked for', (tester) async {
      expect(await pump(tester, show: false), isEmpty);
      expect(find.text('AL'), findsOneWidget);
    });

    for (final on in [true, false]) {
      testWidgets('edge Account and Profile follow the choice: $on', (
        tester,
      ) async {
        final store = FakeAccountPreferencesStore()
          ..stored = AccountPreferences(useProviderProfile: on);
        for (final w in [const AccountScreen(), const AccountSection()]) {
          final asked = <String>[];
          await pumpThemed(
            tester,
            SizedBox(height: 700, child: w),
            overrides: [
              ...signedInOverrides(auth: FakeAuthRepository(user: _user)),
              accountPreferencesStoreProvider.overrideWithValue(store),
              accountImageProvider.overrideWithValue((url) {
                asked.add(url);
                return MemoryImage(_png);
              }),
            ],
          );
          expect(asked.isNotEmpty, on, reason: '${w.runtimeType}');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    testWidgets('edge the photo is not asked for before the choice loads', (
      tester,
    ) async {
      final asked = <String>[];
      await pumpThemed(
        tester,
        const AccountSection(),
        overrides: [
          ...signedInOverrides(auth: FakeAuthRepository(user: _user)),
          useProviderProfileProvider.overrideWith(
            (ref) => StreamController<bool>().stream,
          ),
          accountImageProvider.overrideWithValue((url) {
            asked.add(url);
            return MemoryImage(_png);
          }),
        ],
      );
      expect(asked, isEmpty);
    });
  });
}
