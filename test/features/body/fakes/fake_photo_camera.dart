import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:repforge/features/body/data/photo_camera.dart';

class FakePhotoCamera implements PhotoCamera {
  FakePhotoCamera({this.available = const [CameraLens.back, CameraLens.front]});

  List<CameraLens> available;
  // Thrown by open() until cleared (AC5: denied, then allowed in settings).
  Object? openError;
  CameraLens? opened;
  final opens = <CameraLens>[];
  var closes = 0;
  final shot = Uint8List.fromList([9, 9, 9]);

  static const previewKey = ValueKey('fakeCamera.preview');

  @override
  Future<List<CameraLens>> lenses() async => available;

  @override
  Future<void> open(CameraLens lens) async {
    opens.add(lens);
    if (openError case final e?) throw e;
    opened = lens;
  }

  @override
  Widget preview({Widget? overlay}) => SizedBox(
    key: previewKey,
    width: 300,
    height: 400,
    child: Stack(fit: StackFit.expand, children: [?overlay]),
  );

  @override
  Future<Uint8List> capture() async => shot;

  @override
  Future<void> close() async {
    opened = null;
    closes++;
  }
}
