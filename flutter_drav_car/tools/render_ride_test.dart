// Run on macOS with flutter test tools/render_ride_test.dart.
// This exports actual Flutter game widgets at a few repeatable driving states.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_driver/game/game_model.dart';
import 'package:little_driver/main.dart';
import 'package:little_driver/game/road_painter.dart';

void main() {
  testWidgets('Export the three playable landscapes', (tester) async {
    const size = Size(390, 804);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final messenger = tester.binding.defaultBinaryMessenger;
    const channel = MethodChannel('little_driver/tilt');
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.runAsync(() async {
      final sdk = File('android/local.properties')
          .readAsLinesSync()
          .firstWhere((x) => x.startsWith('flutter.sdk='))
          .split('=')
          .last;
      final fonts = {
        'Roboto': '/System/Library/Fonts/STHeiti Medium.ttc',
        'MaterialIcons':
            '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      };
      for (final f in fonts.entries) {
        final data = await File(f.value).readAsBytes();
        await (FontLoader(
          f.key,
        )..addFont(Future.value(ByteData.sublistView(data)))).load();
      }
    });
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: key, child: const LittleDriverApp()),
    );
    await tester.pump();
    await tester.ensureVisible(find.text('开车出发'));
    await tester.tap(find.text('开车出发'));
    await tester.pump();
    final dynamic state = tester.state(find.byType(DriverHome));
    final pics = <ui.Image>[];
    final GameModel game = state.game;
    for (var i = 0; i < 3; i++) {
      state.scene = i;
      game
        ..state = PlayState.driving
        ..spawnIn = 200
        ..distance = [.62, 2.38, 4.58][i]
        ..rideTime = 21
        ..time = 69
        ..coins = 18
        ..x = 0
        ..target = 0
        ..cameraX = 0
        ..lean = 0
        ..lateralSpeed = 0
        ..transition = 0
        ..impact = 0
        ..form = VehicleForm.car
        ..formTime = 0;
      game.sparks.clear();
      game.items.clear();
      game.inventory[PowerUp.bubble] = 1;
      if (i == 1) game.transform(VehicleForm.plane);
      if (i == 2) game.transform(VehicleForm.tank);
      game
        ..transition = 0
        ..formTime = i == 0 ? 0 : 7;
      game.sparks.clear();
      game.items.addAll([
        for (final t in [.22, .325, .43, .535])
          RoadItem(i == 0 ? .72 : 0, t, ItemKind.coin),
        RoadItem(-.72, .53, ItemKind.cone),
        RoadItem(.72, .115, ItemKind.cone),
        RoadItem(i == 0 ? 0 : .72, .30, ItemKind.magnet),
      ]);
      game.steer(
        i == 0
            ? .36
            : i == 1
            ? -.52
            : .40,
      );
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump();
      expect(tester.takeException(), isNull);
      final layer =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        pics.add(await layer.toImage(pixelRatio: 1.5));
      });
    }
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      for (var i = 0; i < pics.length; i++) {
        canvas.drawImage(
          pics[i],
          Offset(i * pics[i].width.toDouble(), 0),
          Paint(),
        );
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(pics[0].width * 3, pics[0].height);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/qa/v14-ride.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      for (final pic in pics) {
        pic.dispose();
      }
      image.dispose();
      picture.dispose();
    });
    // Optional repeatable motion sequence, using the same physics and widget tree.
    const output = String.fromEnvironment('RIDE_FRAMES');
    if (output.isNotEmpty) {
      state.scene = 0;
      final demo = GameModel(random: Random(14))
        ..state = PlayState.driving
        ..spawnIn = 500
        ..distance = .48
        ..rideTime = 13
        ..time = 77
        ..coins = 9;
      state.game = demo;
      demo.inventory[PowerUp.bubble] = 1;
      demo.items.addAll([
        for (final t in [.59, .485, .38]) RoadItem(.72, t, ItemKind.coin),
        RoadItem(0, .51, ItemKind.cone),
        RoadItem(0, .25, ItemKind.coin),
        RoadItem(-.72, .11, ItemKind.plane),
        RoadItem(.72, .13, ItemKind.cone),
        RoadItem(-.72, -.05, ItemKind.coin),
        RoadItem(-.72, -.23, ItemKind.cone),
        for (final t in [-.31, -.415, -.52]) RoadItem(0, t, ItemKind.coin),
        RoadItem(.72, -.58, ItemKind.cone),
        RoadItem(0, -.66, ItemKind.cone),
      ]);
      RoadPainter.rewardLabels[1] = TextPainter(
        text: const TextSpan(
          text: '+1',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xffffe585),
            shadows: [Shadow(blurRadius: 2, offset: Offset(0, 1))],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      for (var f = 0; f < 75; f++) {
        if (f == 2) demo.steer(.72);
        if (f == 18) demo.steer(0);
        if (f == 25) demo.steer(-.72);
        if (f == 52) demo.steer(0);
        await tester.pump(const Duration(milliseconds: 70));
        await tester.pump();
        final layer =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final frame = await layer.toImage(pixelRatio: 1);
          final png = await frame.toByteData(format: ui.ImageByteFormat.png);
          await File('$output/ride-$f.png')
              .writeAsBytes(png!.buffer.asUint8List());
          frame.dispose();
        });
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
