import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:little_driver/game/game_model.dart';
import 'package:little_driver/game/road_painter.dart';
import 'package:little_driver/main.dart';

GameModel ride() => GameModel(random: Random(23))
  ..state = PlayState.driving
  ..spawnIn = 500
  ..rideTime = 10;
void advance(GameModel game, int frames, {int hz = 60}) {
  for (var i = 0; i < frames; i++) {
    game.update(1 / hz);
  }
}

void main() {
  test('Rapid changes of steering retain inertia and track the same path at different frame rates', () {
    final samples = <double>[];
    for (final hz in [30, 60, 120]) {
      final g = ride()..steer(.82);
      advance(g, hz ~/ 10, hz: hz);
      expect(g.lateralSpeed, greaterThan(0));
      expect(g.cameraX, inExclusiveRange(0, g.x));
      expect(g.turnLoad, inInclusiveRange(.1, 1.0));
      final old = g.x;
      g.steer(-.8);
      g.update(.001);
      expect(g.x, greaterThan(old));
      advance(g, hz ~/ 5, hz: hz);
      expect(g.x, inExclusiveRange(-.81, -.5));
      samples.add(g.x);
      advance(g, hz, hz: hz);
      expect(g.x, closeTo(-.8, .001));
      expect(g.cameraX, closeTo(-.8, .002));
      expect(g.lean.abs(), lessThan(.001));
    }
    for (final x in samples) {
      expect(x, closeTo(samples.first, .00001));
    }
  });

  test(
    'Impact progressively slows, pitches and recovers, without losing coins',
    () {
      final g = ride()..coins = 9;
      final speed = g.speed;
      g.items.add(RoadItem(0, .74, ItemKind.cone));
      advance(g, 1);
      expect(g.speed, speed);
      advance(g, 2);
      expect(g.speed, inExclusiveRange(speed * .56, speed));
      expect(g.bodyPitch, greaterThan(0));
      advance(g, 20);
      expect(g.speed, closeTo(speed * .51, .002));
      g.pause();
      final snapshot = [g.brake, g.bodyPitch, g.cameraX, g.time, g.distance];
      advance(g, 90);
      expect([g.brake, g.bodyPitch, g.cameraX, g.time, g.distance], snapshot);
      g.resume();
      advance(g, 100);
      expect(g.coins, 9);
      expect(g.speed, closeTo(speed, .001));
    },
  );

  test('Coins forgive small errors, and obstacle audio pans toward the passed cone', () {
    for (final side in [-1.0, 1.0]) {
      final g = ride();
      g.items.addAll([
        RoadItem(side * .29, .75, ItemKind.coin),
        RoadItem(side * .41, .76, ItemKind.cone),
      ]);
      advance(g, 40);
      expect(g.coins, 1);
      expect(g.bumps, 0);
      expect(g.events.where((e) => e == 'near'), hasLength(1));
      expect(g.passPan.sign, side);
    }
  });

  test('Sensor dead zone is continuous, sample rates agree, recalibration needs a valid reading', () {
    for (final hz in [25, 50, 100]) {
      final t = TiltController()..sample(0, 9.81, 0);
      expect(t.sample(-.29, 9.81, 0), 0);
      expect(t.sample(-.32, 9.81, 0).abs(), lessThan(.002));
      for (var i = 0; i < hz; i++) {
        t.sample(-2.3, 9.4, 0, dt: 1 / hz);
      }
      expect(t.filtered, closeTo(.454, .012));
      t.awaitNeutral();
      expect(t.sample(0, 0, 9.8), 0);
      expect(t.hasReading, isFalse);
      expect(t.sample(-3.5, 8, 0), 0);
      expect(t.hasReading, isTrue);
      expect(t.sample(-3.5, 8, 0), 0);
    }
  });

  test(
    'Starter row and all later reward lanes are reachable in one lane change',
    () {
      final g = ride()..distance = 5;
      double previous = 0;
      for (var i = 0; i < 500; i++) {
        g.items.clear();
        g.spawn();
        final lane = g.items.firstWhere((item) => item.kind != ItemKind.cone).x;
        if (i == 0) expect(lane, 0);
        expect((lane - previous).abs(), lessThanOrEqualTo(.72));
        previous = lane;
      }
    },
  );

  test('Three separate start beeps, one go, and no new row after the finish marker', () {
    final g = GameModel()..start();
    advance(g, 185);
    expect(g.events.where((e) => e == 'start'), hasLength(3));
    expect(g.events.where((e) => e == 'go'), hasLength(1));
    g
      ..time = 2
      ..spawnIn = 0;
    advance(g, 140);
    expect(g.rows, 0);
    expect(g.state, PlayState.finished);
    expect(g.events.last, 'finish');
  });

  test('Projected road stays ordered at the horizon, curves and full steering lock', () {
    for (final distance in [0.0, .5, 1.8, 2.5, 4.2, 6.4]) {
      for (final x in [-1.0, 0.0, 1.0]) {
        final road = RoadProjection(const Size(320, 568), distance, x);
        var y = 0.0;
        for (var i = 0; i <= 100; i++) {
          final t = i / 100;
          final point = road.project(x, t);
          expect(point.dy, greaterThan(y));
          expect(
            point.dx,
            inExclusiveRange(road.edge(-1, t).dx, road.edge(1, t).dx),
          );
          y = point.dy;
        }
        expect(road.project(x, .76).dy / 568, inExclusiveRange(.71, .75));
      }
    }
  });

  testWidgets(
    'Small phone keeps tilt-only steering, compact feedback, horn and pause controls usable',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      const sensor = MethodChannel('little_driver/tilt');
      const audio = MethodChannel('little_driver/platform');
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(sensor, (_) async => null);
      messenger.setMockMethodCallHandler(audio, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(sensor, null);
        messenger.setMockMethodCallHandler(audio, null);
      });
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const LittleDriverApp());
      await tester.pump();
      await tester.ensureVisible(find.text('开车出发'));
      await tester.tap(find.text('开车出发'));
      await tester.pump();
      final dynamic state = tester.state(find.byType(DriverHome));
      final GameModel g = state.game;
      g
        ..state = PlayState.driving
        ..coins = 130
        ..combo = 15
        ..comboTime = 2
        ..steer(.62);
      g.transform(VehicleForm.tank);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('撞开路障'), findsOneWidget);
      expect(find.textContaining('连吃'), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
      final driving =
          calls.lastWhere((e) => e.method == 'drive').arguments as Map;
      expect(driving['turn'], greaterThan(0));
      expect(driving['form'], 'tank');
      await tester.tap(find.bySemanticsLabel('按喇叭'));
      await tester.pump();
      expect(
        calls.where(
          (c) => c.method == 'sound' && c.arguments['name'] == 'horn',
        ),
        hasLength(1),
      );
      await tester.tap(find.byTooltip('暂停'));
      await tester.pump();
      expect(g.state, PlayState.paused);
      expect(
        calls.lastWhere((e) => e.method == 'drive').arguments['playing'],
        false,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
