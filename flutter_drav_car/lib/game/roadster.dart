part of 'road_painter.dart';

// A small rear-view roadster. Panel corners, wheel contact points and roof
// are projected in vehicle space, so a turn reveals the outside flank.
extension _Roadster on RoadPainter {
  void roadster(Offset origin, double width) {
    c.save();
    c.translate(origin.dx, origin.dy);
    c.scale(width / 108);
    final yaw = game.lean * 1.23 - game.x * .085;
    final ca = cos(yaw), sa = sin(yaw);
    Offset v(double x, double height, double depth) {
      final z = depth * ca - x * sa;
      final scale = 1 / (1 + .00175 * z);
      return Offset(
        (x * ca + depth * sa) * scale,
        (-height - z * .455) * scale,
      );
    }

    void panel(List<Offset> pts, List<Color> colors, {bool across = false}) {
      final path = Path()..addPolygon(pts, true);
      _shade(path, path.getBounds(), colors, across: across);
    }

    final pose = RidePose(game);
    // Tyres track the road. Only the suspended mass rolls and pitches.
    for (final side in [-1.0, 1.0]) {
      for (final z in [74.0, 9.0]) {
        final center = v(42 * side, 12, z);
        c.save();
        c.translate(center.dx, center.dy);
        c.scale(z > 30 ? .86 : 1.0);
        c.rotate(side * game.turnLoad * .035);
        gradientBox(const Rect.fromLTWH(-10, -17, 20, 33), const [
          Color(0xff121c29),
          Color(0xff394453),
          Color(0xff17202c),
        ], 5);
        for (var i = 0; i < 4; i++) {
          final y = 14 - ((i * 6 + game.distance * 144) % 24);
          line(Offset(-7, y), Offset(0, y - 2), const Color(0xff525969), 1.45);
          line(Offset(7, y), Offset(0, y - 2), const Color(0xff525969), 1.45);
        }
        c.restore();
      }
    }
    c.translate(0, pose.suspension - game.bodyPitch * 10);
    c.rotate(
      -game.lean * .33 + (game.rocking ? sin(game.motion * .52) * .015 : 0),
    );
    c.scale(1 + game.bodyPitch * .13, 1 - game.bodyPitch);
    final mast = v(28, 68, 56);
    final flutter = sin(game.rideTime * 11) * 2.4;
    final tip = mast.translate(
      -game.lean * 17 + sin(game.motion * 1.13) * 1.35,
      -18 + flutter * .25,
    );
    line(mast, tip, const Color(0xff4d5656), 1.6);
    final flag = Path()
      ..moveTo(tip.dx, tip.dy)
      ..relativeQuadraticBezierTo(9, flutter + 1, 17, 4 + flutter)
      ..relativeQuadraticBezierTo(-10, 3 - flutter, -17, 6 - flutter)
      ..close();
    _shade(flag, flag.getBounds(), const [
      Color(0xff78eaf6),
      Color(0xff0384ac),
    ]);
    oval(tip.translate(5, 4.6), 1.7, 1.7, Colors.white);
    for (final side in [-1.0, 1.0]) {
      panel(
        [
          v(side * 50, 11, 5),
          v(side * 53, 14, 79),
          v(side * 46, 33, 93),
          v(side * 45, 42, 19),
        ],
        const [Color(0xffffae34), Color(0xffda451b), Color(0xff983211)],
      );
      panel(
        [
          v(side * 47, 35, 5),
          v(side * 48, 39, 78),
          v(side * 30, 45, 89),
          v(side * 28, 44, 14),
        ],
        const [Color(0xffffdd69), Color(0xffff7c19)],
      );
      line(
        v(side * 34, 44, 27),
        v(side * 51, 45, 51),
        const Color(0xff1d3347),
        3,
      );
      final mirror = v(side * 53, 46, 51);
      gradientBox(Rect.fromCenter(center: mirror, width: 14, height: 9), const [
        Color(0xffffe592),
        Color(0xfffc731e),
        Color(0xffb6300e),
      ], 4);
      line(
        mirror.translate(-4, 1),
        mirror.translate(4, 1),
        const Color(0xff405c72),
        3.8,
      );
    }
    panel(
      [v(-37, 40, 14), v(-29, 66, 38), v(29, 66, 38), v(37, 40, 14)],
      const [Color(0xffffac2b), Color(0xfff25419)],
    );
    // Cabin glazing and rounded roof, with independent highlights on each side.
    for (final side in [-1.0, 1.0]) {
      panel(
        [
          v(side * 36, 41, 15),
          v(side * 29, 67, 39),
          v(side * 26, 66, 73),
          v(side * 35, 43, 88),
        ],
        const [Color(0xff96def7), Color(0xff376180), Color(0xff162f4e)],
      );
      line(
        v(side * 34, 43, 19),
        v(side * 28, 64, 40),
        const Color(0xffffb13b),
        4.4,
      );
      line(
        v(side * 29, 65, 41),
        v(side * 26, 65, 74),
        const Color(0xffffcf4b),
        3.6,
      );
    }
    final roof = Path()..moveTo(v(-31, 65, 39).dx, v(-31, 65, 39).dy);
    void curve(Path path, Offset mid, Offset end) =>
        path.quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
    curve(roof, v(-33, 71, 75), v(-23, 68, 79));
    curve(roof, v(0, 72, 81), v(23, 68, 79));
    curve(roof, v(33, 71, 75), v(31, 65, 39));
    curve(roof, v(0, 69, 36), v(-31, 65, 39));
    _shade(roof, roof.getBounds(), const [
      Color(0xfffff4ae),
      Color(0xffffb633),
      Color(0xffff8022),
    ]);
    for (final x in [-6.0, 6.0]) {
      panel(
        [
          v(x - 3, 66.6, 39),
          v(x - 3, 70, 78),
          v(x + 3, 70, 78),
          v(x + 3, 66.6, 39),
        ],
        const [Color(0xffffffff), Color(0xffffecd1)],
      );
    }
    final glass = Path()..moveTo(v(-30, 43, 20).dx, v(-30, 43, 20).dy);
    curve(glass, v(-28, 64, 41), v(-23, 64, 39));
    curve(glass, v(0, 68, 37), v(23, 64, 39));
    curve(glass, v(28, 64, 41), v(30, 43, 20));
    curve(glass, v(0, 40, 18), v(-30, 43, 20));
    _shade(glass, glass.getBounds(), const [
      Color(0xff263c59),
      Color(0xff3c7799),
      Color(0xff89dcdf),
    ]);
    c.save();
    c.clipPath(glass);
    for (final x in [-14.0, 14.0]) {
      final p = v(x, 46, 22);
      box(
        Rect.fromCenter(center: p, width: 16, height: 13),
        const Color(0xff254863),
        5,
      );
      line(
        p.translate(-4, -4),
        p.translate(4, -4),
        const Color(0xff47809b),
        1.7,
      );
    }
    final gleam = sin(game.distance * 4.9) * 14 + game.lean * 27;
    final reflection = Path()
      ..moveTo(-35, -66)
      ..quadraticBezierTo(gleam, -48, 37, -67)
      ..lineTo(36, -41)
      ..lineTo(-35, -41)
      ..close();
    _fill(reflection, const Color(0x3688e0f3));
    for (final x in [-17.0, -8.0]) {
      line(
        v(x + gleam, 43, 18),
        v(x + gleam + 16, 68, 41),
        const Color(0x55d6fdff),
        x == -17 ? 6 : 2,
      );
    }
    c.restore();
    line(
      v(-9, 62, 38),
      v(9, 62, 38),
      game.slow > 0 ? const Color(0xffff3923) : const Color(0xffb72c23),
      2.6,
    );
    panel(
      [v(-48, 36, 2), v(-37, 42, 21), v(37, 42, 21), v(48, 36, 2)],
      const [Color(0xffffdf73), Color(0xffffa22d), Color(0xfff06419)],
    );
    for (final x in [-6.0, 6.0]) {
      panel(
        [v(x - 3, 36, 2), v(x - 3, 42, 21), v(x + 3, 42, 21), v(x + 3, 36, 2)],
        const [Color(0xfffffcea), Color(0xffffebbb)],
      );
    }
    c.save();
    c.rotate(sa * .43);
    final body = Path()
      ..moveTo(-50, -33)
      ..quadraticBezierTo(-48, -43, -34, -40)
      ..quadraticBezierTo(0, -34, 34, -40)
      ..quadraticBezierTo(48, -43, 50, -33)
      ..lineTo(48, -15)
      ..quadraticBezierTo(47, -6, 36, -6)
      ..lineTo(-36, -6)
      ..quadraticBezierTo(-47, -6, -48, -15)
      ..close();
    _shade(body, body.getBounds(), const [
      Color(0xffffbf38),
      Color(0xfffe7720),
      Color(0xffdc4310),
      Color(0xff962f1d),
    ]);
    c.save();
    c.clipPath(body);
    final shine = sin(game.motion * .39) * 60 + game.lean * 47;
    line(
      Offset(shine - 11, -5),
      Offset(shine + 12, -49),
      const Color(0x27fff5bd),
      14,
    );
    line(
      Offset(shine + 1, -5),
      Offset(shine + 24, -49),
      const Color(0x41fff7ba),
      3,
    );
    c.restore();
    for (final x in [-6.0, 6.0]) {
      box(Rect.fromLTWH(x - 3, -37, 6, 28), const Color(0xffffeccd), 1);
    }
    final bumper = Path()
      ..moveTo(-47, -17)
      ..quadraticBezierTo(0, -11, 47, -17)
      ..lineTo(44, -9)
      ..quadraticBezierTo(42, -4, 36, -4)
      ..lineTo(-36, -4)
      ..quadraticBezierTo(-43, -4, -47, -17)
      ..close();
    _shade(bumper, bumper.getBounds(), const [
      Color(0xff5a7283),
      Color(0xff162338),
    ]);
    line(
      const Offset(-42, -16),
      const Offset(42, -16),
      const Color(0xffffca63),
      1.4,
    );
    for (final side in [-1.0, 1.0]) {
      final tail = Offset(side * 33, -29);
      gradientBox(Rect.fromCenter(center: tail, width: 24, height: 13), const [
        Color(0xff922525),
        Color(0xff3c2731),
      ], 6);
      final braking = game.brake > .12;
      if (braking) _glow(tail, 22, 18, const Color(0xeaff3928));
      gradientBox(
        Rect.fromCenter(center: tail, width: 20, height: 9),
        braking
            ? const [Color(0xfffff0b3), Color(0xffff4b2a)]
            : const [Color(0xffff7775), Color(0xffe62036), Color(0xffae1026)],
        4,
      );
      line(
        tail.translate(-6, -2),
        tail.translate(6, -2),
        const Color(0xfffee2c9),
        1.45,
      );
      final turn =
          game.lean * side > .055 || (game.target - game.x) * side > .2;
      if (braking) {
        _glow(tail.translate(0, 30), 15, 6, const Color(0x83ff6946));
      }
      oval(
        tail.translate(side * 6, 1),
        2.1,
        2.1,
        turn ? const Color(0xffffff87) : const Color(0xffff9c39),
      );
      if (turn) {
        _glow(tail.translate(side * 6, 1), 10, 9, const Color(0xbaffcb37));
      }
      final pipe = Offset(side * 32, -8);
      oval(pipe, 6, 3.4, const Color(0xffb8d0d6));
      oval(pipe, 4, 2.2, const Color(0xff172431));
      oval(Offset(side * 44, -36), 3, 1.5, const Color(0xbffff3bd));
    }
    gradientBox(const Rect.fromLTWH(-15, -24, 30, 13), const [
      Color(0xff384d61),
      Color(0xff152839),
    ], 3);
    box(const Rect.fromLTWH(-13, -22.5, 26, 10), const Color(0xffffedbf), 2);
    for (var i = 0; i < 3; i++) {
      final x = (i - 1) * 7.0;
      poly([
        for (var j = 0; j < 10; j++)
          Offset(
            x + cos(j * pi / 5 - pi / 2) * (j.isEven ? 3.5 : 1.8),
            -17.5 + sin(j * pi / 5 - pi / 2) * (j.isEven ? 3.5 : 1.8),
          ),
      ], const Color(0xffd18b22));
    }
    oval(const Offset(0, -31), 5.5, 4.8, const Color(0xfff9f7eb));
    oval(const Offset(0, -31), 3.8, 3.4, const Color(0xff227999));
    line(const Offset(-1, -32), const Offset(1, -32), Colors.white, 1.1);
    c.restore();
    c.restore();
  }
}
