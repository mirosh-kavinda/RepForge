import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import 'photo_camera.dart';

const _deniedCodes = {
  'CameraAccessDenied',
  'CameraAccessDeniedWithoutPrompt',
  'CameraAccessRestricted',
};

class CameraPhotoCamera implements PhotoCamera {
  CameraController? _controller;
  List<CameraDescription>? _cameras;

  Future<List<CameraDescription>> _all() async {
    try {
      return _cameras ??= await availableCameras();
    } on CameraException catch (e) {
      if (_deniedCodes.contains(e.code)) throw const CameraDenied();
      throw const CameraUnavailable();
    }
  }

  static CameraLens? _lens(CameraDescription d) => switch (d.lensDirection) {
    CameraLensDirection.back => CameraLens.back,
    CameraLensDirection.front => CameraLens.front,
    CameraLensDirection.external => null,
  };

  @override
  Future<List<CameraLens>> lenses() async {
    final found = {for (final d in await _all()) ?_lens(d)};
    return [
      for (final l in CameraLens.values)
        if (found.contains(l)) l,
    ];
  }

  @override
  Future<void> open(CameraLens lens) async {
    await close();
    final cams = await _all();
    final d = cams.where((c) => _lens(c) == lens).firstOrNull;
    if (d == null) throw const CameraUnavailable();
    final c = CameraController(
      d,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await c.initialize();
      _controller = c;
    } on CameraException catch (e) {
      await c.dispose();
      if (_deniedCodes.contains(e.code)) throw const CameraDenied();
      throw const CameraUnavailable();
    }
  }

  @override
  Widget preview({Widget? overlay}) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    return CameraPreview(c, child: overlay);
  }

  @override
  Future<Uint8List> capture() async {
    final c = _controller;
    if (c == null) throw const CameraUnavailable();
    final XFile shot;
    try {
      shot = await c.takePicture();
    } on CameraException {
      throw const CameraUnavailable();
    }
    // The plugin's temp copy goes at once; only the bytes in memory remain
    // until Save (edge: app killed before Save keeps nothing).
    try {
      return await shot.readAsBytes();
    } finally {
      final f = File(shot.path);
      if (f.existsSync()) await f.delete();
    }
  }

  @override
  Future<void> close() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}
