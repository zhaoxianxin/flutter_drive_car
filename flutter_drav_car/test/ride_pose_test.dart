import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:little_driver/game/game_model.dart';
import 'package:little_driver/game/ride_pose.dart';
import 'package:little_driver/game/road_painter.dart';

GameModel driving() => GameModel(random: Random(1))
  ..state = PlayState.driving
  ..distance = 3.125
  ..rideTime = 14
  ..spawnIn = 300;

void main() {
  test('A planted foot travels exactly with a point on the moving track', () {
    final origin = RunStep(0).trackOffset;
    for (var i = 0; i <= 100; i++) {
      final phase = RunStep.contact * (i / 100);
      final step = RunStep(phase);
      expect(step.lift, 0);
      expect(step.trackOffset - origin, closeTo(phase * RunStep.stride, 1e-9));
    }
    expect(RunStep(.64).lift, greaterThan(20));
    for (final t in [RunStep.contact, 1.0]) {
      expect(
        RunStep(t - .000001).forward,
        closeTo(RunStep(t + .000001).forward, .001),
      );
      expect(
        RunStep(t - .000001).lift,
        closeTo(RunStep(t + .000001).lift, .001),
      );
    }
  });

  for (final form in [VehicleForm.dinosaur, VehicleForm.peppa]) {
    test(
      '${form.name} alternates feet and opposing arm swings, pauses mid-step',
      () {
        final game = driving()..transform(form);
        final pose = RidePose(game);
        expect(pose.cycle, 0);
        var airborne = 0, left = 0, right = 0;
        for (var i = 0; i < 120; i++) {
          final a = pose.step(-1), b = pose.step(1);
          expect(a.planted && b.planted, isFalse);
          expect(a.arm, closeTo(-b.arm, 1e-10));
          if (a.planted) left++;
          if (b.planted) right++;
          if (!a.planted && !b.planted) airborne++;
          game.update(1 / 60);
        }
        expect(min(left, right), greaterThan(28));
        expect(airborne, greaterThan(15));
        final paused = [
          pose.cycle,
          pose.step(1).lift,
          pose.sway,
          pose.bounce,
          pose.suspension,
        ];
        game.pause();
        game.update(.1);
        expect([
          pose.cycle,
          pose.step(1).lift,
          pose.sway,
          pose.bounce,
          pose.suspension,
        ], paused);
        game.resume();
        game.update(.05);
        expect(pose.cycle, greaterThan(paused.first));
      },
    );
  }
  test('Takeoff and landing are smooth and the outgoing airframe persists for the transition', () {
    final g = driving()..transform(VehicleForm.plane);
    final pose = RidePose(g);
    expect(pose.flight, 0);
    expect(pose.morph, 0);
    var prev = 0.0;
    for (var i = 0; i < 602; i++) {
      g.update(1 / 60);
      expect((pose.flight - prev).abs(), lessThan(.034));
      if (i > 58 && i < 542) expect(pose.flight, 1);
      prev = pose.flight;
    }
    expect(g.form, VehicleForm.car);
    expect(g.previousForm, VehicleForm.plane);
    expect(pose.flight, 0);
    expect(pose.morph, inExclusiveRange(0, 1));
  });

  test('Each smash ejects separate fragments to both sides, then gravity brings them down', () {
    final g = driving()..shatter(0, .75);
    expect(g.sparks.where((p) => p.vx < 0), hasLength(9));
    expect(g.sparks.where((p) => p.vx > 0), hasLength(9));
    expect(g.sparks.every((p) => p.vy < 0), isTrue);
    for (var i = 0; i < 25; i++) {
      g.update(1 / 60);
    }
    expect(g.sparks.every((p) => p.vy > 0), isTrue);
    expect(g.sparks.every((p) => p.x.abs() > .42), isTrue);
  });

  test('All vehicle forms, active powers and pickups can be painted in all three worlds', () {
    for (final world in WorldTheme.all) {
      for (final form in VehicleForm.values) {
        final game = driving()
          ..transform(form)
          ..transition = 0
          ..formTime = form == VehicleForm.car ? 0 : 2.5
          ..shield = 1
          ..rainbowTime = 1
          ..magnetTime = 1
          ..lean = -.19;
        game.items.addAll([
          for (final kind in ItemKind.values)
            RoadItem(.72, .07 + kind.index * .074, kind),
        ]);
        for (final size in [const ui.Size(320, 568), const ui.Size(430, 932)]) {
          final recorder = ui.PictureRecorder();
          final canvas = ui.Canvas(recorder);
          RoadPainter(game: game, world: world).paint(canvas, size);
          expect(canvas.getSaveCount(), 1);
          recorder.endRecording().dispose();
        }
      }
    }
  });
}
