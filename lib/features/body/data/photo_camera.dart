import 'dart:typed_data';

import 'package:flutter/widgets.dart';

enum CameraLens { back, front }

// AC5: the user (or a policy) turned the camera off for the app.
class CameraDenied implements Exception {
  const CameraDenied();
}

// The camera exists but could not start (busy, broken).
class CameraUnavailable implements Exception {
  const CameraUnavailable();
}

// In data/, not domain/: it hands the screen a preview widget.
abstract interface class PhotoCamera {
  // Lenses on this phone, back first. Empty when there is no camera.
  Future<List<CameraLens>> lenses();

  // Throws CameraDenied or CameraUnavailable.
  Future<void> open(CameraLens lens);

  // The live view; overlay is drawn in the same box, so it lines up (AC3).
  Widget preview({Widget? overlay});

  // JPEG bytes; held in memory until the user saves (edge: app killed).
  Future<Uint8List> capture();

  Future<void> close();
}
