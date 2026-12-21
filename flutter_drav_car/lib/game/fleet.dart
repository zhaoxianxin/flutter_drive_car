part of 'road_painter.dart';

extension _Fleet on RoadPainter {
  void _stroke(Path path, Color color, double width) {
    brush
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color
      ..shader = null;
    c.drawPath(path, brush);
    brush.style = PaintingStyle.fill;
  }

  void _ball(Offset p, double rx, double ry, List<Color> colors) {
    final box = Rect.fromCenter(center: p, width: rx * 2, height: ry * 2);
    brush
      ..style = PaintingStyle.fill
      ..color = Colors.white
      ..shader = RadialGradient(
        center: const Alignment(.34, -.58),
        radius: .85,
        colors: colors,
      ).createShader(box);
    c.drawOval(box, brush);
    brush.shader = null;
  }

  void _star(Offset p, double r, Color color, {int tips = 5}) {
    poly([
      for (var i = 0; i < 2 * tips; i++)
        p +
            Offset.fromDirection(
              i * pi / tips - pi / 2,
              r *
                  (i.isEven
                      ? 1
                      : tips == 5
                      ? .49
                      : .23),
            ),
    ], color);
  }

  void vehicle(Offset p, double width) {
    final pose = RidePose(game), flight = pose.flight, phase = pose.morph;
    if (game.rainbowTime > 0) {
      const ribbon = [
        0xfffa6e92,
        0xffffbf4d,
        0xff66ebaa,
        0xff76d8ff,
        0xffb695fc,
      ];
      for (var i = 0; i < 5; i++) {
        final path = Path();
        for (var j = 0; j <= 10; j++) {
          final t = j * .1;
          final x =
              (i - 2) * (.14 + .09 * t) +
              .08 * t * sin(7 * t - game.rideTime * 9) -
              game.lean * t * 1.5;
          final pt = p.translate(width * x, width * (t * 1.16 - .23));
          if (j == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        _stroke(path, Color(ribbon[i]).withValues(alpha: .65), width * .145);
      }
    }
    final shadow = p.translate(-width * (.06 + .12 * flight), 0);
    _glow(
      shadow,
      width * (.84 + .14 * flight),
      width * (.235 + .07 * flight),
      Color.lerp(const Color(0xd516202c), const Color(0x7f1b3143), flight)!,
    );
    if (game.form == VehicleForm.tank || game.form == VehicleForm.car) {
      oval(
        p.translate(0, -width * .01),
        width * .48,
        width * .067,
        const Color(0x74304350),
      );
    }
    if (game.moving || game.state == PlayState.paused) motionTrail(p, width);
    c.save();
    c.translate(p.dx, p.dy);
    if (phase < 1) {
      // Contract the old form, then spring out of the same expanding flash.
      final u = ((phase - .22) / .78).clamp(0.0, 1.0);
      final old = phase < .22;
      final scale = old
          ? 1 - .78 * easeUnit(phase / .22)
          : .22 + .78 * easeUnit(u * 2.26) + sin(pi * u) * .095;
      final gleam = sin(pi * easeUnit(phase / .70));
      _glow(
        Offset(0, -width * .45),
        width,
        width,
        Color.fromRGBO(255, 240, 141, gleam * .88),
      );
      c.translate(0, -width * (.42 * (1 - scale) + .10 * sin(pi * phase)));
      c.scale(scale);
    }
    final shown = phase < .22 ? game.previousForm : game.form;
    if (shown == VehicleForm.plane) {
      c.translate(
        0,
        width *
            flight *
            (-.24 + (game.rocking ? sin(game.rideTime * 3.25) * .037 : 0)),
      );
    }
    if (game.impact > 0) c.rotate(sin(game.impact * 50) * .022);
    drawForm(shown, Offset.zero, width);
    c.restore();
    if (game.transition > 0 || game.impact > 0) pulseRing(p, width);
  }

  void drawForm(
    VehicleForm form,
    Offset p,
    double width, {
    bool miniature = false,
  }) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(width / 100);
    switch (form) {
      case VehicleForm.car:
        roadster(Offset.zero, 100);
      case VehicleForm.plane:
        _plane(miniature);
      case VehicleForm.tank:
        _tank(miniature);
      case VehicleForm.dinosaur:
        runner(false, miniature: miniature);
      case VehicleForm.peppa:
        runner(true, miniature: miniature);
    }
    c.restore();
  }

  void _plane(bool miniature) {
    final lean = miniature ? 0.0 : game.lean;
    final bank =
        lean * 1.54 + (game.rocking ? .044 * sin(game.rideTime * 2.23) : 0.0);
    c.translate(0, -48);
    c.rotate(bank);
    final blade = game.rideTime * 15.5;
    c.save();
    c.translate(0, -47);
    c.scale(1, .36);
    oval(Offset.zero, 32, 32, const Color(0x48b7ecff));
    c.rotate(blade);
    for (var i = 0; i < 3; i++) {
      c.rotate(pi * 2 / 3);
      for (var j = 1; j <= 3; j++) {
        final a = Offset.fromDirection(-.20 * j, 30);
        line(Offset.zero, a, const Color(0x35effaff), 5);
      }
      line(Offset.zero, const Offset(30, 0), const Color(0xff476483), 5.3);
      line(
        const Offset(25, 0),
        const Offset(30, 0),
        const Color(0xffffda67),
        5.6,
      );
    }
    c.restore();
    _ball(const Offset(0, -48), 7, 5, const [
      Color(0xfffffeee),
      Color(0xffef6242),
      Color(0xff9c2c31),
    ]);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final flex = miniature
          ? 0.0
          : (1.8 * sin(game.motion * 1.25) + side * lean * 19);
      final wing = Path()
        ..moveTo(9, -28)
        ..lineTo(70, -6 + flex)
        ..quadraticBezierTo(81, -2 + flex, 79, 13 + flex)
        ..lineTo(78, 17 + flex)
        ..quadraticBezierTo(77, 20 + flex, 69, 18 + flex)
        ..lineTo(10, 6)
        ..close();
      _fill(wing.shift(const Offset(0, 4)), const Color(0xff175382));
      _shade(wing, wing.getBounds(), const [
        Color(0xffcefcfe),
        Color(0xff40c6ea),
        Color(0xff2287c6),
      ]);
      c.save();
      c.clipPath(wing);
      line(
        const Offset(12, -25),
        Offset(79, 0 + flex),
        const Color(0xcbffffff),
        3,
      );
      for (final x in [51.0, 63.0]) {
        line(
          Offset(x, -18 + flex),
          Offset(x - 6, 24 + flex),
          const Color(0xffffeeaa),
          7,
        );
      }
      line(
        const Offset(23, 3),
        Offset(74, 14 + flex),
        const Color(0x9b16619d),
        1.3,
      );
      c.restore();
      final lamp = Offset(78, 11 + flex);
      final color = side > 0
          ? const Color(0xff62f8be)
          : const Color(0xffff6153);
      _glow(
        lamp,
        10,
        10,
        color.withValues(alpha: .62 + .32 * sin(game.rideTime * 5)),
      );
      oval(lamp, 2.5, 3.7, color);
      c.restore();
    }
    final hull = Path()
      ..moveTo(-4, 44)
      ..cubicTo(-9, 34, -22, -34, -10, -43)
      ..quadraticBezierTo(0, -53, 10, -43)
      ..cubicTo(22, -34, 9, 34, 4, 44)
      ..close();
    _shade(hull, hull.getBounds(), const [
      Color(0xffbe431d),
      Color(0xffff9225),
      Color(0xffffed88),
      Color(0xffed7620),
    ], across: true);
    _ball(const Offset(0, -20), 11.5, 19, const [
      Color(0xffc2fcff),
      Color(0xff3285b4),
      Color(0xff183961),
    ]);
    _stroke(
      Path()
        ..moveTo(4, -34)
        ..quadraticBezierTo(10, -28, 8, -19),
      const Color(0xcaffffff),
      2.8,
    );
    _stroke(
      Path()
        ..moveTo(-10, -14)
        ..quadraticBezierTo(0, -7, 10, -14),
      const Color(0xffd4f8f9),
      1.8,
    );
    for (final side in [-1.0, 1.0]) {
      final tail = Path()
        ..addPolygon([
          const Offset(0, 19),
          Offset(35 * side, 34),
          Offset(34 * side, 45),
          const Offset(0, 38),
        ], true);
      _fill(tail.shift(const Offset(0, 2)), const Color(0xff175880));
      _shade(tail, tail.getBounds(), const [
        Color(0xff8bf8ff),
        Color(0xff1294c6),
      ]);
      line(
        Offset(20 * side, 31),
        Offset(20 * side, 40),
        const Color(0xffffce51),
        4,
      );
    }
    line(
      const Offset(0, 41),
      Offset(lean * 24, 15),
      const Color(0xffc94524),
      10,
    );
    line(
      const Offset(1, 39),
      Offset(lean * 24 + 1, 15),
      const Color(0xffff8b34),
      6,
    );
    oval(Offset(lean * 24, 16), 4, 2.5, const Color(0xffffdc75));
  }

  void _tank(bool miniature) {
    final lean = miniature ? 0.0 : game.lean;
    c.rotate(lean * .45);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(side * 40, -38);
      gradientBox(const Rect.fromLTWH(-13, -36, 26, 77), const [
        Color(0xff455760),
        Color(0xff142731),
        Color(0xff2b4046),
      ], 9);
      c.clipRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-12, -35, 24, 75),
          const Radius.circular(8),
        ),
      );
      for (var i = 0; i < 11; i++) {
        final y = -40 + (8 * i + game.distance * 360 + side * game.x * 10) % 88;
        gradientBox(Rect.fromLTWH(-11, y, 22, 6.3), const [
          Color(0xff93aba4),
          Color(0xff405659),
          Color(0xff20373f),
        ], 1.7);
        line(Offset(-7, y + 1), Offset(6, y + 1), const Color(0x8cc1d4bf), 1.3);
      }
      c.restore();
    }
    c.translate(0, miniature ? 0 : RidePose(game).suspension * .86);
    gradientBox(const Rect.fromLTWH(-40, -81, 80, 76), const [
      Color(0xffdded8a),
      Color(0xff6baf69),
      Color(0xff246658),
    ], 11);
    gradientBox(const Rect.fromLTWH(-38, -24, 76, 24), const [
      Color(0xff639c57),
      Color(0xff286356),
      Color(0xff194749),
    ], 6);
    for (final side in [-1.0, 1.0]) {
      line(
        Offset(36 * side, -68),
        Offset(36 * side, -30),
        const Color(0x88ddfd90),
        4,
      );
      line(
        Offset(24 * side, -8),
        Offset(32 * side, -8),
        const Color(0xfffb6a35),
        6,
      );
      line(
        Offset(24 * side, -9),
        Offset(32 * side, -9),
        const Color(0xffffdf77),
        2.2,
      );
    }
    for (var i = 0; i < 3; i++) {
      line(
        Offset(-14, -7.0 - 4 * i),
        Offset(14, -7.0 - 4 * i),
        const Color(0xff123e3a),
        2.3,
      );
    }
    c.translate(0, -49);
    c.rotate(lean * 1.2 + .113 * sin(game.rideTime * 2.2));
    _ball(const Offset(0, 4), 32, 26, const [
      Color(0xff708445),
      Color(0xff245549),
    ]);
    gradientBox(const Rect.fromLTWH(-30, -23, 60, 45), const [
      Color(0xffcff380),
      Color(0xff82c669),
      Color(0xff448657),
    ], 15);
    line(
      const Offset(0, -7),
      const Offset(0, -59),
      const Color(0xff2f6650),
      14,
    );
    line(const Offset(2, -7), const Offset(2, -59), const Color(0xff89bd68), 8);
    gradientBox(const Rect.fromLTWH(-10, -65, 20, 13), const [
      Color(0xffcce776),
      Color(0xff478958),
      Color(0xff346353),
    ], 4);
    _ball(const Offset(0, 4), 17, 14, const [
      Color(0xffdbf394),
      Color(0xff78b159),
      Color(0xff306855),
    ]);
    _star(const Offset(0, 4), 10, const Color(0xffffe8a0));
    for (final side in [-1.0, 1.0]) {
      oval(Offset(22 * side, 11), 2, 2, const Color(0xffd5ea83));
    }
  }
}
