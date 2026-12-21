part of 'road_painter.dart';

/// Rear view. Coordinates are in a 100-unit local frame with the road at y=0.
/// The hips, shoulders, ankles and hands do not share a single rigid transform.
extension _Runners on RoadPainter {
  void runner(bool pig, {required bool miniature}) {
    final pose = RidePose(game);
    final sway = pose.sway, rise = pose.bounce;
    final steering = miniature ? 0.0 : game.lean;
    final hip = Offset(sway, -32 - rise);
    final turn = 13 * steering;
    final skin = pig ? const Color(0xffed8976) : const Color(0xff288465);
    final light = pig ? const Color(0xffffd3ae) : const Color(0xff89e889);
    final suit = pig ? const Color(0xff13759a) : const Color(0xff1f936c);
    final legs = [-1, 1];
    if (pose.step(1).forward > pose.step(-1).forward) {
      legs[0] = 1;
      legs[1] = -1;
    }
    for (final side in legs) {
      final step = pose.step(side);
      // Project the stance against the same stretch of road that goes
      // under the player. This keeps the planted shoe from skating.
      final depth = .76 + step.trackOffset;
      final size = min(s.width * .263, s.height * .15);
      final contactY = miniature
          ? -step.forward * .55
          : (road.groundY(depth) - road.groundY(.76)) * 100 / size;
      final foot = Offset(
        side * (16.0 + step.sole * 7) - turn,
        -5 + contactY - step.lift,
      );
      if (!miniature) {
        final ground = Offset(foot.dx, contactY);
        _glow(
          ground,
          13,
          4,
          Color.lerp(
            const Color(0x99312626),
            const Color(0x00252631),
            step.sole,
          )!,
        );
        // A pair of short puffs trails the last foot to push off.
        if (step.recovery > 0 && step.recovery < .52) {
          final t = step.recovery / .52;
          for (final i in [0, 1]) {
            oval(
              Offset(side * (16 + t * (9 + 6.0 * i)), 15 + t * (16 - i * 8)),
              (2.3 + 3 * t),
              (1.5 + t),
              const Color(0xffffe5b6).withValues(alpha: .64 * (1 - t)),
            );
          }
        }
      }
      // Two-link leg in the sagittal plane. Bend the knee towards the
      // vanishing point, while the trailing boot turns its sole to the camera.
      final joint = hip.translate(side * 11.0, 0);
      final dz = step.forward, down = -hip.dy - 5 - step.lift;
      final span = max(.001, sqrt(down * down + dz * dz));
      final bend = sqrt(max(0.0, 20 * 20 - span * span / 4));
      final knee = Offset(
        (joint.dx + foot.dx) * .5 + side * 2.8 + turn,
        hip.dy +
            down * .5 -
            dz / span * bend +
            contactY * .5 -
            .45 * bend * down / span,
      );
      line(joint, knee, suit, 17);
      line(knee, foot, skin, 13);
      line(knee.translate(2, -1), foot.translate(2, -1), light, 7);
      c.save();
      c.translate(foot.dx, foot.dy);
      c.rotate(side * (.11 + step.sole * .24));
      final shoeScale = 1 - step.forward * .004;
      c.scale(shoeScale, shoeScale);
      final shoe = Rect.fromLTRB(-9, -7, 9, 6 + step.sole * 2);
      gradientBox(
        shoe,
        pig
            ? const [Color(0xffffe477), Color(0xfffb922d), Color(0xffbe4d2c)]
            : const [Color(0xffa3ed7e), Color(0xff39b97c), Color(0xff157058)],
        6,
      );
      final level = 4 - 2 * step.sole;
      oval(
        Offset(0, level),
        8.5,
        2 + 6 * step.sole,
        pig ? const Color(0xff4c384c) : const Color(0xffbf7c35),
      );
      oval(
        Offset(.4, level),
        7,
        1.3 + 5.1 * step.sole,
        pig ? const Color(0xffffcf75) : const Color(0xffffdc85),
      );
      if (step.sole > .3) {
        for (final n in [-1, 1]) {
          line(
            Offset(-3, level + n * step.sole * 2),
            Offset(3, level + n * step.sole * 2),
            const Color(0xffdb8a3b),
            1.3,
          );
        }
      }
      c.restore();
    }

    c.save();
    c.translate(hip.dx, hip.dy);
    c.rotate(steering * .54 - sway * .018);
    for (final side in [-1, 1]) {
      final swing = pose.step(side).arm; // Opposite the leg on this side.
      final shoulder = Offset(side * 16.0, -20);
      final elbow = Offset(side * (27.0 + swing * 4), -12 + swing * 8);
      final hand = Offset(
        side * (32 + 3 * swing) + 1.7 * sway,
        -17 + 14 * swing,
      );
      line(shoulder, elbow, suit, 13);
      line(elbow, hand, skin, 9.5);
      line(elbow.translate(1.6, -1), hand.translate(1.6, -1), light, 4);
      _ball(hand, 6.1 + swing, 6.6 + swing, [
        light,
        skin,
        pig ? const Color(0xffaf5152) : const Color(0xff186156),
      ]);
      if (!pig) {
        for (final x in [-2.3, 1.4]) {
          oval(hand.translate(x, 4.1), 1.5, 2.1, const Color(0xffffebb1));
        }
      }
    }
    _ball(
      const Offset(0, -9),
      22,
      24,
      pig
          ? const [Color(0xff88e6eb), Color(0xff23b1c9), Color(0xff175783)]
          : const [Color(0xffc5fa77), Color(0xff5aca78), Color(0xff167657)],
    );
    for (final side in [-1.0, 1.0]) {
      if (pig) {
        line(
          Offset(13 * side, -24),
          Offset(15 * side, -7),
          const Color(0xffffc449),
          4.3,
        );
        oval(Offset(side * 14, -6), 2, 2, const Color(0xffffedaf));
      } else {
        for (final i in [0, 1, 2]) {
          oval(
            Offset(side * (10.0 + i * 2), -16 + i * 5.0),
            3.1 - i * .6,
            2.6 - i * .6,
            const Color(0xff319766),
          );
        }
      }
    }
    final wave = game.motion * 1.65;
    if (pig) {
      // Two loose ends of the neckerchief have different phase and length.
      final flutter = sin(wave) * 5 - turn * 2;
      for (final tail in [1.0, .64]) {
        final flag = Path()
          ..moveTo(-8, -26)
          ..cubicTo(
            -21,
            -19,
            -20 + flutter,
            -10,
            -39 * tail + flutter,
            -13 + 6 * tail + sin(wave + tail) * 6,
          )
          ..relativeLineTo(2, 6)
          ..relativeLineTo(-4, 3)
          ..quadraticBezierTo(-20 + flutter, -1, -5, -20)
          ..close();
        _shade(flag, flag.getBounds(), const [
          Color(0xffbd3744),
          Color(0xfff84e4a),
          Color(0xffffae4a),
        ]);
      }
      final curl = Path()
        ..moveTo(0, 5)
        ..cubicTo(11, 4, 10, 16, 2, 15)
        ..cubicTo(-5, 14, -2, 8, 1, 9)
        ..quadraticBezierTo(3, 10, 2, 12)
        ..quadraticBezierTo(6, 16, 12 + sin(wave) * 3, 11);
      _stroke(curl, const Color(0xff99464b), 4.7);
      _stroke(curl, const Color(0xffffb493), 3.1);
      line(
        const Offset(-18, -25),
        const Offset(18, -25),
        const Color(0xffc83639),
        9,
      );
      line(
        const Offset(-17, -27),
        const Offset(17, -27),
        const Color(0xffff7949),
        6,
      );
    } else {
      // Chain of tapering sections follows the hips, tip lagging the base.
      Offset tailPoint(double t) => Offset(
        5 * t + (23 * sin(pose.cycle * 2 * pi - t * 1.5) - turn * 4) * t,
        -7 + t * 26 + 5 * sin(t * pi),
      );
      // Build the outside edge once to avoid seams between tail segments.
      final left = <Offset>[], right = <Offset>[];
      for (var i = 0; i <= 14; i++) {
        final t = i / 14;
        final at = tailPoint(t);
        final tangent = tailPoint(t + .008) - tailPoint(t - .008);
        final normal = Offset(-tangent.dy, tangent.dx) / tangent.distance;
        final radius = 10.2 - 9.2 * t;
        left.add(at + normal * radius);
        right.add(at - normal * radius);
      }
      final tail = Path()..addPolygon([...left, ...right.reversed], true);
      _shade(tail, tail.getBounds(), const [
        Color(0xff4fbf71),
        Color(0xff208359),
        Color(0xffb3d958),
      ]);
      _stroke(Path()..addPolygon(right, false), const Color(0x996fd66d), 1.4);
      for (final k in [5, 4, 3, 2, 1, 0]) {
        final at = k < 3 ? Offset(0, -24.0 + 8 * k) : tailPoint((k - 3) * .27);
        _fin(at, k < 3 ? 5 : 4.6 - (k - 3) * .85);
      }
    }
    // Show the crown and back of the head only. The head stabilizes against
    // pelvis rotation and looks slightly into a bend.
    c.translate(turn * 1.5 - sway * .65, -45 + 1.6 * sin(game.motion * 1.25));
    c.rotate(sway * .013);
    if (pig) {
      _ball(const Offset(0, 4), 25, 20, const [
        Color(0xffffd9b9),
        Color(0xffffa787),
        Color(0xffb95954),
      ]);
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.scale(side, 1);
        c.translate(23, -5);
        c.rotate(-.11 + .14 * sin(wave + side));
        final ear = Path()
          ..moveTo(-7, -7)
          ..quadraticBezierTo(6, -22, 14, -16)
          ..quadraticBezierTo(14, -3, 4, 6)
          ..quadraticBezierTo(-7, 5, -7, -7)
          ..close();
        _shade(ear, ear.getBounds(), const [
          Color(0xffffd5af),
          Color(0xfff68679),
          Color(0xffca5463),
        ]);
        line(
          const Offset(6, -11),
          const Offset(3, -4),
          const Color(0xffffb09d),
          3,
        );
        c.restore();
      }
      final helmet = Path()
        ..moveTo(-27, 9)
        ..cubicTo(-30, -36, 30, -36, 27, 9)
        ..quadraticBezierTo(0, 20, -27, 9)
        ..close();
      _shade(helmet, helmet.getBounds(), const [
        Color(0xff65f3ee),
        Color(0xff14b5c3),
        Color(0xff075072),
      ]);
      c.save();
      c.clipPath(helmet);
      for (final x in [-6.0, 6.0]) {
        line(Offset(x * .7, -24), Offset(x, 15), const Color(0xffffefd1), 4);
      }
      oval(const Offset(13, -14), 6, 2.4, const Color(0x8bffffff));
      c.restore();
      _stroke(
        Path()
          ..moveTo(-26, 9)
          ..quadraticBezierTo(0, 19, 26, 9),
        const Color(0xff19354a),
        4.8,
      );
      _ball(const Offset(0, 0), 10, 10, const [
        Color(0xffffefd2),
        Color(0xffffbd43),
        Color(0xffda742f),
      ]);
      _star(Offset.zero, 7.6, const Color(0xfffffbe4));
    } else {
      _ball(const Offset(0, 1), 27, 22, const [
        Color(0xffc5f686),
        Color(0xff74d674),
        Color(0xff228761),
      ]);
      for (final side in [-1.0, 1.0]) {
        _ball(Offset(side * 17, -11), 10, 9, const [
          Color(0xffc7f390),
          Color(0xff78cf71),
          Color(0xff56b86a),
        ]);
        for (var i = 0; i < 3; i++) {
          oval(
            Offset(side * (14 + 5.0 * (i % 2)), 2.0 + i * 5),
            3.2 - i * .37,
            2.5 - i * .2,
            const Color(0xff43aa66),
          );
        }
      }
      for (final i in [0, 1, 2, 3]) {
        _fin(Offset(0, -17.0 + i * 11), 7.4 - i * .58);
      }
    }
    c.restore();
  }

  void _fin(Offset p, double r) {
    final shape = Path()
      ..moveTo(p.dx - r, p.dy)
      ..relativeQuadraticBezierTo(r * .4, -r * 1.9, r, -r * 1.9)
      ..relativeQuadraticBezierTo(r * .6, 0, r, r * 1.9)
      ..relativeQuadraticBezierTo(-r, r * .87, -2 * r, 0)
      ..close();
    _shade(shape, shape.getBounds(), const [
      Color(0xffffe485),
      Color(0xffff9535),
      Color(0xffc9572b),
    ], across: true);
  }
}
