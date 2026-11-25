import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/photo_folder.dart';

void main() {
  test(
    'BOD-02 edge: camera leftovers are cleared, other temp files kept',
    () async {
      final tmp = await Directory.systemTemp.createTemp('rf_tmp');
      addTearDown(() => tmp.delete(recursive: true));
      final android = File('${tmp.path}/CAP123.jpg')..writeAsBytesSync([1]);
      final ios = File('${tmp.path}/camera/pictures/x.jpg')
        ..createSync(recursive: true);
      final other = File('${tmp.path}/notes.txt')..writeAsStringSync('keep');

      await deleteCameraLeftovers(temp: tmp);

      expect(android.existsSync(), isFalse);
      expect(ios.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
    },
  );
}
