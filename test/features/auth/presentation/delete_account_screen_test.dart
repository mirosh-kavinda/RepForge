import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/app/theme/rf_tokens.dart';
import 'package:repforge/app/widgets/rf_button.dart';
import 'package:repforge/features/auth/domain/account_deletion.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';
import 'package:repforge/features/auth/presentation/delete_account_screen.dart';
import 'package:repforge/features/auth/presentation/pending_deletion_banner.dart';
import 'package:repforge/features/auth/presentation/sign_in_screen.dart';
import 'package:repforge/features/export/presentation/export_screen.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/onboarding/presentation/welcome_screen.dart';
import 'package:repforge/features/settings/presentation/backup_screen.dart';
import 'package:repforge/features/settings/presentation/profile_screen.dart';

import '../../logger/fake_session_repository.dart';
import '../../settings/settings_app.dart';
import '../fake_account_deletion.dart';
import '../fake_auth_repository.dart';
import 'auth_app.dart';

const google = AuthUser(
  uid: 'u1',
  kind: AuthKind.account,
  providers: {SignInProvider.google},
);
const email = AuthUser(
  uid: 'u1',
  kind: AuthKind.account,
  email: 'a@b.co',
  emailVerified: true,
  providers: {SignInProvider.password},
);

void main() {
  late FakeAccountDeletion deletion;

  Future<void> profile(
    WidgetTester tester, {
    AuthUser? user = google,
    FakeAccountDeletion? fake,
    FakeSessionRepository? sessions,
    double textScale = 1,
  }) => pumpProfile(
    tester,
    auth: FakeAuthRepository(user: user),
    deletion: deletion = fake ?? FakeAccountDeletion(),
    sessions: sessions,
    textScale: textScale,
  );

  Future<void> open(
    WidgetTester tester, {
    AuthUser? user = google,
    FakeAccountDeletion? fake,
    FakeSessionRepository? sessions,
    double textScale = 1,
  }) async {
    await profile(
      tester,
      user: user,
      fake: fake,
      sessions: sessions,
      textScale: textScale,
    );
    await scrollTo(tester, find.byKey(ProfileScreen.deleteKey));
    await tester.ensureVisible(find.byKey(ProfileScreen.deleteKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ProfileScreen.deleteKey));
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, Finder f) async {
    await scrollTo(tester, f);
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String word) async {
    await show(tester, find.byKey(DeleteAccountScreen.wordKey));
    await tester.enterText(find.byKey(DeleteAccountScreen.wordKey), word);
    await tester.pumpAndSettle();
    await show(tester, find.byKey(DeleteAccountScreen.deleteKey));
  }

  bool enabled(WidgetTester tester) =>
      tester
          .widget<RfButton>(find.byKey(DeleteAccountScreen.deleteKey))
          .onPressed !=
      null;

  Future<void> tapDelete(WidgetTester tester) async {
    await tester.tap(find.byKey(DeleteAccountScreen.deleteKey));
    await tester.pump();
    await tester.pump();
  }

  group('DEL-01 profile row', () {
    for (final (user, label) in [
      (google, 'Delete account and data'),
      (AuthUser.localGuest(id: 'g'), 'Delete my data'),
    ]) {
      testWidgets('AC1 AC8 last, in the missed role: $label', (tester) async {
        await profile(tester, user: user);
        await scrollTo(tester, find.text(label));
        final row = find.byKey(ProfileScreen.deleteKey);
        final title = tester.widget<Text>(find.text(label));
        final colors = RfColors.of(tester.element(row));
        expect(title.style!.color, colors.missedInk);
        expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
        await scrollTo(tester, row);
        expect(
          tester.getTopLeft(row).dy,
          greaterThan(
            tester.getBottomLeft(find.byKey(ProfileScreen.exportKey)).dy + 24,
          ),
        );
      });
    }
  });

  group('DEL-01 screen', () {
    testWidgets('AC2 says what goes, for good, and offers Export', (
      tester,
    ) async {
      await open(tester);
      for (final s in [
        'Your backup in the cloud',
        'Every workout, plan and custom exercise',
        'Body data and settings',
        'Goals and check-ins',
        'Progress photos on this phone',
        'Your sign-in to RepForge',
        "It can't be undone.",
      ]) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
      expect(find.text('The workout you have in progress'), findsNothing);
      await show(tester, find.byKey(DeleteAccountScreen.exportKey));
      await tester.tap(find.byKey(DeleteAccountScreen.exportKey));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ExportScreen), findsOneWidget);
    });

    testWidgets('AC2 AC8 a guest has no backup or sign-in to lose', (
      tester,
    ) async {
      await open(tester, user: AuthUser.localGuest(id: 'g'));
      expect(find.text('Your backup in the cloud'), findsNothing);
      expect(find.text('Your sign-in to RepForge'), findsNothing);
      await type(tester, 'DELETE');
      await tapDelete(tester);
      expect(deletion.calls, [null]);
    });

    testWidgets('edge says so when a workout is in progress', (tester) async {
      await open(
        tester,
        sessions: FakeSessionRepository(
          active: WorkoutSession(
            id: 's',
            name: 'Push',
            exercises: const [],
            date: DateTime.utc(2026, 11, 24),
            startedAt: DateTime.utc(2026, 11, 24, 7),
          ),
        ),
      );
      expect(find.text('The workout you have in progress'), findsOneWidget);
    });

    testWidgets('AC3 disabled until DELETE is typed', (tester) async {
      await open(tester);
      await show(tester, find.byKey(DeleteAccountScreen.deleteKey));
      expect(enabled(tester), isFalse);
      for (final wrong in ['DELET', 'delete', 'DELETED']) {
        await type(tester, wrong);
        expect(enabled(tester), isFalse, reason: wrong);
      }
      await type(tester, 'DELETE');
      expect(enabled(tester), isTrue);
    });

    testWidgets('AC5 an email account also needs its password', (tester) async {
      await open(
        tester,
        user: email,
        fake: FakeAccountDeletion(outcome: DeletionOutcome.wrongPassword),
      );
      await type(tester, 'DELETE');
      expect(enabled(tester), isFalse);
      await tester.enterText(
        find.byKey(DeleteAccountScreen.passwordKey),
        'secret-1',
      );
      await tester.pumpAndSettle();
      await show(tester, find.byKey(DeleteAccountScreen.deleteKey));
      await tapDelete(tester);
      expect(deletion.calls, ['secret-1']);
      expect(
        find.text('Wrong password. Nothing more was deleted.'),
        findsOneWidget,
      );
    });

    for (final (outcome, text) in [
      (
        DeletionOutcome.offline,
        'You need a connection to delete your account. Nothing more was deleted.',
      ),
      (
        DeletionOutcome.incomplete,
        "Deleting didn't finish. Try again to delete the rest.",
      ),
      (
        DeletionOutcome.wrongAccount,
        "That's a different account. Choose the one you're signed in with.",
      ),
      (
        DeletionOutcome.notConfirmed,
        "Couldn't confirm it's you. Nothing more was deleted. Try again.",
      ),
    ]) {
      testWidgets('AC4 AC5 AC7 ${outcome.name} in words, can retry', (
        tester,
      ) async {
        await open(tester, fake: FakeAccountDeletion(outcome: outcome));
        await type(tester, 'DELETE');
        await tapDelete(tester);
        expect(find.text(text), findsOneWidget);
        await show(tester, find.byKey(DeleteAccountScreen.deleteKey));
        expect(enabled(tester), isTrue);
      });
    }

    testWidgets('AC5 cancelling shows nothing', (tester) async {
      await open(
        tester,
        fake: FakeAccountDeletion(outcome: DeletionOutcome.cancelled),
      );
      await type(tester, 'DELETE');
      await tapDelete(tester);
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(enabled(tester), isTrue);
    });

    testWidgets('AC6 has no tabs to leave by', (tester) async {
      await open(tester);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('AC6 cannot be left or tapped twice while deleting', (
      tester,
    ) async {
      final gate = Completer<void>();
      await open(tester, fake: FakeAccountDeletion()..gate = gate);
      await type(tester, 'DELETE');
      await tapDelete(tester);
      await tester.tap(
        find.byKey(DeleteAccountScreen.deleteKey),
        warnIfMissed: false,
      );
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
      expect(deletion.calls, hasLength(1));
      gate.complete();
      await tester.pump();
    });

    testWidgets('edge signed out half way: offers Sign in', (tester) async {
      await open(
        tester,
        user: null,
        fake: FakeAccountDeletion(
          pendingUid: 'u1',
          outcome: DeletionOutcome.needsSignIn,
        ),
      );
      await type(tester, 'DELETE');
      await tapDelete(tester);
      await show(tester, find.byKey(DeleteAccountScreen.signInKey));
      await tester.tap(find.byKey(DeleteAccountScreen.signInKey));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
      // A guest could never finish it.
      expect(find.text('Skip for now'), findsNothing);
    });

    for (final user in <AuthUser?>[null, AuthUser.localGuest(id: 'g')]) {
      testWidgets('edge no way to sign in: Sign out, after its warning '
          '(${user?.kind.name ?? 'no session'})', (tester) async {
        final repo = FakeAuthRepository(user: user);
        await pumpProfile(
          tester,
          auth: repo,
          deletion: FakeAccountDeletion(
            pendingUid: 'u1',
            outcome: DeletionOutcome.needsSignIn,
          ),
        );
        await show(tester, find.byKey(ProfileScreen.deleteKey));
        await tester.tap(find.byKey(ProfileScreen.deleteKey));
        await tester.pumpAndSettle();
        await type(tester, 'DELETE');
        await tapDelete(tester);
        await show(tester, find.byKey(DeleteAccountScreen.signOutKey));
        await tester.tap(find.byKey(DeleteAccountScreen.signOutKey));
        await tester.pumpAndSettle();
        expect(find.textContaining("deletion isn't finished:"), findsOneWidget);
        expect(repo.calls, isNot(contains('signOut')));
        await tester.tap(find.text('Sign out and remove'));
        await tester.pumpAndSettle();
        expect(repo.calls, contains('signOut'));
      });
    }

    for (final user in [google, email]) {
      testWidgets('NFR-06 fits at 200 % text (${user.confirmWith!.name})', (
        tester,
      ) async {
        await open(tester, user: user, textScale: 2);
        await show(tester, find.byKey(DeleteAccountScreen.deleteKey));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('DEL-01 unfinished', () {
    testWidgets('edge Home offers to finish and opens the screen', (
      tester,
    ) async {
      await profile(tester, fake: FakeAccountDeletion(pendingUid: 'u1'));
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Home'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PendingDeletionBanner.finishKey));
      await tester.pumpAndSettle();
      expect(find.byType(DeleteAccountScreen), findsOneWidget);
    });

    testWidgets('edge signing out says what stays behind', (tester) async {
      await profile(tester, fake: FakeAccountDeletion(pendingUid: 'u1'));
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.textContaining("deletion isn't finished"), findsOneWidget);
    });

    testWidgets('AC6 lands on Welcome once everything is gone', (tester) async {
      final repo = FakeAuthRepository(user: google);
      final app = await AuthApp.pump(
        tester,
        repo: repo,
        choiceMade: true,
        location: Routes.deleteAccount,
        deletion: FakeAccountDeletion(),
      );
      app.choice.add(false);
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
    });

    testWidgets('edge Backup says it is stopped', (tester) async {
      await profile(tester, fake: FakeAccountDeletion(pendingUid: 'u1'));
      await show(tester, find.byKey(ProfileScreen.backupKey));
      await tester.tap(find.byKey(ProfileScreen.backupKey));
      await tester.pumpAndSettle();
      expect(
        find.text("Backup is stopped: an account deletion isn't finished"),
        findsOneWidget,
      );
      expect(
        tester.widget<RfButton>(find.byKey(BackupScreen.nowKey)).onPressed,
        isNull,
      );
    });
  });
}
