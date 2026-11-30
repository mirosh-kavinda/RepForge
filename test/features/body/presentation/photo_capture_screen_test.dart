import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/body/data/photo_camera.dart';
import 'package:repforge/features/body/domain/photo_files.dart';
import 'package:repforge/features/body/domain/progress_photo.dart';
import 'package:repforge/features/body/presentation/body_card.dart';
import 'package:repforge/features/body/presentation/photo_capture_screen.dart';
import 'package:repforge/features/body/presentation/photos_screen.dart';

import '../../../helpers/app_overrides.dart';
import '../fakes/fake_photo_camera.dart';
import '../fakes/fake_photo_repository.dart';
import 'photos_screen_test.dart' show nov21, photo, sep28;

late FakePhotoRepository photos;
late FakePhotoCamera camera;

Future<void> openCamera(
  WidgetTester tester, {
  List<ProgressPhoto> list = const [],
  PhotoPose last = PhotoPose.front,
  bool ghostOn = true,
  FakePhotoCamera? cam,
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  photos = FakePhotoRepository(photos: list)
    ..last = last
    ..ghostOn = ghostOn;
  camera = cam ?? FakePhotoCamera();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(photos: photos, camera: camera),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: const RepForgeApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Progress'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(BodyCard.photosKey),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.byKey(BodyCard.photosKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(BodyCard.photosKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(PhotosScreen.addKey));
  await tester.pumpAndSettle();
}

Future<void> resume(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pump();
  for (final s in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pumpAndSettle();
}

void main() {
  group('BOD-02 capture screen', () {
    testWidgets('AC2 live camera with pose, shutter, switch and close', (
      tester,
    ) async {
      await openCamera(tester);
      expect(find.byType(PhotoCaptureScreen), findsOneWidget);
      expect(camera.opened, CameraLens.back);
      expect(find.byKey(FakePhotoCamera.previewKey), findsOneWidget);
      expect(find.text('Front photo'), findsOneWidget);
      for (final pose in ['Front', 'Side', 'Back']) {
        expect(find.text(pose), findsOneWidget);
      }
      expect(find.byKey(PhotoCaptureScreen.shutterKey), findsOneWidget);
      expect(find.byKey(PhotoCaptureScreen.switchKey), findsOneWidget);

      await tester.tap(find.text('Side'));
      await tester.pumpAndSettle();
      expect(find.text('Side photo'), findsOneWidget);

      await tester.tap(find.byKey(PhotoCaptureScreen.closeKey));
      await tester.pumpAndSettle();
      expect(find.byType(PhotosScreen), findsOneWidget);
      expect(camera.opened, isNull);
    });

    testWidgets('AC2 the last pose used is the default', (tester) async {
      await openCamera(tester, last: PhotoPose.back);
      expect(find.text('Back photo'), findsOneWidget);
    });

    testWidgets('AC3 the last photo in the pose shows over the camera; the '
        'toggle hides it and is remembered', (tester) async {
      await openCamera(tester, list: [photo('a', sep28), photo('c', nov21)]);
      expect(find.byKey(PhotoCaptureScreen.ghostKey), findsOneWidget);
      expect(find.text('Line up with your last photo'), findsOneWidget);
      expect(find.text('Ghost overlay · last photo Nov 21'), findsOneWidget);
      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byKey(PhotoCaptureScreen.ghostKey),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, ghostOpacity);

      await tester.tap(find.byKey(PhotoCaptureScreen.ghostToggleKey));
      await tester.pumpAndSettle();
      expect(find.byKey(PhotoCaptureScreen.ghostKey), findsNothing);
      expect(photos.ghostOn, isFalse);
    });

    testWidgets('AC3 no photo in the pose: no ghost and no toggle', (
      tester,
    ) async {
      await openCamera(tester, list: [photo('a', sep28)]);
      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();
      expect(find.byKey(PhotoCaptureScreen.ghostKey), findsNothing);
      expect(find.byKey(PhotoCaptureScreen.ghostToggleKey), findsNothing);
      expect(find.text('Same spot, same light, morning works best'), findsOne);
    });

    testWidgets('AC3 the ghost is mirrored only on the front lens', (
      tester,
    ) async {
      await openCamera(tester, list: [photo('a', sep28)]);
      double flipX() => tester
          .widget<Transform>(
            find.descendant(
              of: find.byKey(PhotoCaptureScreen.ghostKey),
              matching: find.byType(Transform),
            ),
          )
          .transform
          .storage[0];
      expect(flipX(), 1);

      await tester.tap(find.byKey(PhotoCaptureScreen.switchKey));
      await tester.pumpAndSettle();
      expect(camera.opened, CameraLens.front);
      expect(flipX(), -1);
    });

    testWidgets('AC4 shutter, Retake, then Save stores it and returns', (
      tester,
    ) async {
      await openCamera(tester, last: PhotoPose.side);
      await tester.tap(find.byKey(PhotoCaptureScreen.shutterKey));
      await tester.pumpAndSettle();
      expect(find.byKey(PhotoCaptureScreen.retakeKey), findsOneWidget);
      expect(find.byKey(PhotoCaptureScreen.saveKey), findsOneWidget);

      await tester.tap(find.byKey(PhotoCaptureScreen.retakeKey));
      await tester.pumpAndSettle();
      expect(find.byKey(FakePhotoCamera.previewKey), findsOneWidget);
      expect(photos.added, isEmpty);

      await tester.tap(find.byKey(PhotoCaptureScreen.shutterKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PhotoCaptureScreen.saveKey));
      await tester.pumpAndSettle();
      expect(photos.added.single.$1, PhotoPose.side);
      expect(photos.added.single.$2, camera.shot);
      // Back on screen 20, on the saved pose, showing the new photo.
      expect(find.byType(PhotosScreen), findsOneWidget);
      expect(find.text('ALL PHOTOS · SIDE'), findsOneWidget);
      expect(find.byKey(PhotosScreen.thumbKey('new0')), findsOneWidget);
    });

    testWidgets('edge: no space keeps the review and says so', (tester) async {
      await openCamera(tester);
      photos.failAdd = const NoSpaceFailure();
      await tester.tap(find.byKey(PhotoCaptureScreen.shutterKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(PhotoCaptureScreen.saveKey));
      await tester.pumpAndSettle();
      expect(find.text('Not enough space on this phone'), findsOneWidget);
      expect(find.byKey(PhotoCaptureScreen.saveKey), findsOneWidget);
    });

    testWidgets('AC5 denied: message and Open settings; allowed on return '
        'opens the camera', (tester) async {
      await openCamera(
        tester,
        cam: FakePhotoCamera()..openError = const CameraDenied(),
      );
      expect(find.textContaining('The camera is off for RepForge'), findsOne);
      expect(find.byKey(PhotoCaptureScreen.settingsKey), findsOneWidget);
      expect(find.byKey(FakePhotoCamera.previewKey), findsNothing);

      camera.openError = null;
      await resume(tester);
      expect(find.byKey(FakePhotoCamera.previewKey), findsOneWidget);
      expect(camera.opened, CameraLens.back);
    });

    testWidgets('camera unavailable: Try again opens it', (tester) async {
      await openCamera(
        tester,
        cam: FakePhotoCamera()..openError = const CameraUnavailable(),
      );
      expect(find.text('Camera unavailable'), findsOneWidget);
      camera.openError = null;
      await tester.tap(find.byKey(PhotoCaptureScreen.retryKey));
      await tester.pumpAndSettle();
      expect(find.byKey(FakePhotoCamera.previewKey), findsOneWidget);
    });

    testWidgets('the camera is released while away and opened on return', (
      tester,
    ) async {
      await openCamera(tester);
      final closes = camera.closes;
      await resume(tester);
      expect(camera.closes, greaterThan(closes));
      expect(camera.opened, CameraLens.back);
      expect(find.byKey(FakePhotoCamera.previewKey), findsOneWidget);
    });

    testWidgets('edge: one lens hides switch camera; front-only opens front', (
      tester,
    ) async {
      await openCamera(
        tester,
        cam: FakePhotoCamera(available: const [CameraLens.front]),
      );
      expect(find.byKey(PhotoCaptureScreen.switchKey), findsNothing);
      expect(camera.opened, CameraLens.front);
    });

    testWidgets('NFR-06 at 200 % text: no overflow, labelled controls', (
      tester,
    ) async {
      await openCamera(tester, list: [photo('a', sep28)], textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Take photo'), findsOneWidget);
      expect(find.byTooltip('Switch camera'), findsOneWidget);
      expect(find.byTooltip('Close camera'), findsOneWidget);
      final shutter = tester.getSize(find.byKey(PhotoCaptureScreen.shutterKey));
      expect(shutter.width, greaterThanOrEqualTo(48));
    });
  });
}
