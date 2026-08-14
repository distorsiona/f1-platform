import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

Future<void> _inspect(String assetPath) async {
  final ByteData data = await rootBundle.load(assetPath);
  final Uint8List bytes = data.buffer.asUint8List();

  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  final ui.FrameInfo frame = await codec.getNextFrame();
  final ui.Image image = frame.image;

  final ByteData? pixels = await image.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  );

  // ignore: avoid_print
  print(
    '$assetPath -> decoded ${image.width}x${image.height}',
  );

  if (pixels == null) {
    // ignore: avoid_print
    print('$assetPath -> FAILED to read pixels');
    return;
  }

  final int w = image.width;
  final int h = image.height;

  final List<List<int>> points = [
    [w ~/ 2, 5],
    [5, h ~/ 2],
    [w - 5, h ~/ 2],
    [w ~/ 2, 20],
  ];

  for (final p in points) {
    final int x = p[0];
    final int y = p[1];
    final int offset = (y * w + x) * 4;
    final int r = pixels.getUint8(offset);
    final int g = pixels.getUint8(offset + 1);
    final int b = pixels.getUint8(offset + 2);
    final int a = pixels.getUint8(offset + 3);
    // ignore: avoid_print
    print('$assetPath px($x,$y) = rgba($r,$g,$b,$a)');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('inspect driver asset alpha channels', () async {
    for (final path in [
      'lib/assets/drivers/piastri.avif',
      'lib/assets/drivers/piastri.png',
      'lib/assets/drivers/_test_reencode.avif',
    ]) {
      await _inspect(path);
    }
  });
}
