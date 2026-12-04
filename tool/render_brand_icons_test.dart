// Renders the brand mark to PNGs used by flutter_launcher_icons.
//
//   flutter test tool/render_brand_icons_test.dart
//   dart run flutter_launcher_icons
//
// To use your own logo instead, replace assets/brand/icon.png and
// assets/brand/icon_foreground.png and run only the second command.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:areesh_olive/core/widgets/brand_mark.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _render(String path, BrandMarkPainter painter, {int size = 1024}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  painter.paint(canvas, ui.Size.square(size.toDouble()));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path)..createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  testWidgets('render brand icons', (tester) async {
    await tester.runAsync(() async {
      // App icon (iOS, legacy Android, web): full-bleed square.
      await _render('assets/brand/icon.png', const BrandMarkPainter(background: BrandBackground.square, scale: .9));
      // Android adaptive icon foreground: mark only, inside the 66% safe zone.
      await _render('assets/brand/icon_foreground.png', const BrandMarkPainter(background: BrandBackground.none, scale: .62));
      // Sharp round favicon for browser tabs (flutter_launcher_icons only makes 16px).
      await _render('web/icons/favicon-64.png', const BrandMarkPainter(background: BrandBackground.circle, scale: .95), size: 64);
      // Round logo for social media, emails, etc.
      await _render('assets/brand/logo.png', const BrandMarkPainter(background: BrandBackground.circle, scale: .9));
    });
  });
}
