// Run with --dart-define=RIDE_FRAMES=/path/to/frames, then encode_motion.swift.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_driver/game/game_model.dart';
import 'package:little_driver/game/road_painter.dart';

void main() {
  testWidgets('Rear view of both runners on the actual road', (tester) async {
    const folder = String.fromEnvironment('RIDE_FRAMES');
    const size = Size(390, 804);
    const panel = Size(292, 350);
    final games = [
      for (final form in [VehicleForm.dinosaur, VehicleForm.peppa])
        GameModel(random: Random(14))
          ..state = PlayState.driving
          ..distance = .4
          ..rideTime = 12
          ..time = 78
          ..spawnIn = 120
          ..transform(form),
    ];
    for (final g in games) {
      for (var i = 0; i < 60; i++) {
        g.update(1 / 60);
      }
      g.items.addAll([
        RoadItem(-.72, .47, ItemKind.cone),
        RoadItem(.72, .18, ItemKind.coin),
        RoadItem(0, .083, ItemKind.cone),
      ]);
    }
    for (var frame = 0; frame < (folder.isEmpty ? 1 : 80); frame++) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (var i = 0; i < 2; i++) {
        final g = games[i];
        if (frame == 16) g.steer(.43);
        if (frame == 34) g.steer(0);
        if (frame == 63) g.steer(-.45);
        g.update(.04);
        final x = i * panel.width;
        canvas.save();
        canvas.translate(x, 0);
        canvas.clipRect(Offset.zero & panel);
        canvas.scale(1.62);
        canvas.translate(-size.width / 2 + panel.width / 3.24 - g.x * 54, -436);
        RoadPainter(game: g, world: WorldTheme.all[i]).paint(canvas, size);
        canvas.restore();
      }
      final picture = recorder.endRecording();
      await tester.runAsync(() async {
        final image = await picture.toImage(
          panel.width.toInt() * 2,
          panel.height.toInt(),
        );
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(
          folder.isEmpty ? 'docs/qa/v14-runners.png' : '$folder/run-$frame.png',
        ).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      picture.dispose();
    }
    if (folder.isNotEmpty) {
      for (final g in games) {
        expect(g.smashed, 1);
        expect(g.bumps, 0);
      }
    }
  });
}
