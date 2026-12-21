part of 'road_painter.dart';

extension _Atmosphere on RoadPainter {
  void sky(double hy, double view, bool sea, bool sweets) {
    final w = s.width, clock = game.rideTime;
    final box = Rect.fromLTRB(0, 0, w, hy * 1.04);
    final warm = .5 + .5 * sin(clock * .088 - .36);
    final zenith = sweets
        ? const Color(0xff6652c0)
        : sea
        ? const Color(0xff0875ca)
        : const Color(0xff2373cd);
    _shade(Path()..addRect(box), box, [
      zenith,
      sweets ? const Color(0xffc298e6) : const Color(0xff62c5fa),
      Color.lerp(
        sweets ? const Color(0xffffbac8) : const Color(0xffb7ecfe),
        const Color(0xffffd4aa),
        warm * .47,
      )!,
      const Color(0xffffedc2),
    ]);
    final sun = Offset(w * (.77 + view * .13), hy * (.575 + .038 * warm));
    final r = min(w * .053, hy * .12);
    _glow(sun, r * 5.4, r * 5.4, const Color(0xbbffe8a3));
    for (var i = 0; i < 5; i++) {
      final a = 1.15 + i * .35 + .07 * sin(clock * .15);
      poly([
        sun,
        sun + Offset.fromDirection(a, r * 6.7),
        sun + Offset.fromDirection(a + .11, r * 6.7),
      ], const Color(0x20fffbd7));
    }
    _glow(sun, r * 2.1, r * 2.1, const Color(0xd0fff7c2));
    _ball(sun, r, r, const [
      Color(0xfffffffe),
      Color(0xfffffbd7),
      Color(0xffffe89d),
    ]);
    // Wind carries high cirrus and lower cumulus at different rates. A full
    // cloud crosses outside the viewport before its position is wrapped.
    for (var i = 0; i < 4; i++) {
      final x = w * ((i * .43 + .14 + clock * .004 + view * .13) % 1.64 - .34);
      final y = hy * (.545 + .16 * sin(1.7 * i + 1.1));
      final path = Path()
        ..moveTo(x, y)
        ..relativeQuadraticBezierTo(w * .12, -hy * .031, w * .32, -hy * .023)
        ..relativeQuadraticBezierTo(-w * .23, hy * .009, -w * .32, hy * .023);
      _fill(path, const Color(0x87fffaf3));
    }
    for (var i = 0; i < 6; i++) {
      final near = i > 2;
      final dx =
          w *
          ((i * .519 +
                      view * (near ? .31 : .15) +
                      clock * (near ? .012 : .006)) %
                  1.65 -
              .33);
      final y = hy * ((near ? .67 : .52) + .082 * sin(i * 3.91 + .5));
      final u =
          min(w, hy * 1.88) * (near ? .075 : .044) * (1 + .21 * sin(i * 3.8));
      _cloudBank(Offset(dx, y), u, i, sweets);
    }
    if (!preview) {
      final bx = w * ((.64 + clock * .007 + view * .24) % 1.22 - .11);
      _balloon(
        Offset(bx, hy * (.596 + .041 * sin(clock * .75))),
        min(w * .036, hy * .055),
        sweets,
      );
      final flock = w * ((clock * .037 + .06 + view * .12) % 1.65 - .3);
      for (var i = 0; i < 4; i++) {
        final x = flock - w * (i - 1.3).abs() * .055;
        final y = hy * (.57 + i * .032 + .034 * sin(clock * .92 - i * .18));
        final span = w * (.012 + .004 * (i % 2));
        final flap = span * (.28 + .64 * sin(clock * 6.3 + i * .93));
        final bird = Path()
          ..moveTo(x - span, y - flap)
          ..quadraticBezierTo(x - span * .43, y - span * .56, x, y)
          ..quadraticBezierTo(
            x + span * .42,
            y - span * .59,
            x + span,
            y - flap,
          );
        _stroke(
          bird,
          sea ? const Color(0xc73b6e8c) : const Color(0xac44577c),
          max(.85, span * .2),
        );
      }
    }
    _mountains(hy, view, sea, sweets);
  }

  void _cloudBank(Offset p, double r, int seed, bool sweets) {
    if (p.dx < -r * 3.3 || p.dx > s.width + r * 3.3) return;
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(r * (seed.isEven ? 1 : -1), r * (.8 + .12 * sin(seed * 3.4)));
    final bank = Path()
      ..moveTo(-3, .08)
      ..quadraticBezierTo(-2.9, -.32, -2.25, -.33)
      ..quadraticBezierTo(-2.01, -.93, -1.18, -.72)
      ..cubicTo(-.84, -1.88, .69, -1.78, .95, -.79)
      ..quadraticBezierTo(1.59, -1.06, 1.89, -.41)
      ..quadraticBezierTo(2.53, -.42, 2.98, .05)
      ..cubicTo(2.1, .25, -2.09, .35, -3, .08)
      ..close();
    _shade(bank, bank.getBounds(), [
      const Color(0xfffffffb),
      const Color(0xfffffff2),
      sweets ? const Color(0xfff0cce4) : const Color(0xffc1dff3),
    ]);
    final rim = Path()
      ..moveTo(-2.49, .04)
      ..quadraticBezierTo(-1.82, -.53, -1.28, -.22)
      ..quadraticBezierTo(-.64, -1.02, .08, -.35)
      ..quadraticBezierTo(.96, -.67, 1.43, -.14)
      ..quadraticBezierTo(2.22, -.42, 2.65, .06)
      ..quadraticBezierTo(.8, .33, -2.49, .04);
    _fill(rim, const Color(0x9afffff9));
    oval(const Offset(-.48, .24), 1.95, .07, const Color(0x59ffffff));
    c.restore();
  }

  void _balloon(Offset p, double r, bool sweets) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(sin(game.rideTime * .94) * .1);
    c.scale(r / 18);
    for (final side in [-1.0, 1.0]) {
      line(
        Offset(5 * side, 15),
        Offset(3 * side, 27),
        const Color(0xff966650),
        1,
      );
    }
    gradientBox(const Rect.fromLTRB(-4, 25, 4, 31), const [
      Color(0xfff1b460),
      Color(0xff884732),
    ], 1.4);
    final envelope = Path()
      ..moveTo(-5, 19)
      ..cubicTo(-8, 12, -20, 5, -18, -8)
      ..cubicTo(-16, -28, 16, -28, 18, -8)
      ..cubicTo(20, 5, 8, 12, 5, 19)
      ..close();
    _shade(
      envelope,
      envelope.getBounds(),
      sweets
          ? const [Color(0xff6951c4), Color(0xfff377bd), Color(0xffffbbcb)]
          : const [Color(0xffb73e38), Color(0xfffc6234), Color(0xffffb44b)],
      across: true,
    );
    for (final side in [-1.0, 1.0]) {
      final ribbon = Path()
        ..moveTo(3 * side, 18)
        ..cubicTo(11 * side, 2, 17 * side, -6, 7 * side, -20)
        ..quadraticBezierTo(5 * side, -21, 1 * side, -21)
        ..quadraticBezierTo(8 * side, -9, side, 18)
        ..close();
      _fill(ribbon, const Color(0xffffedb1));
    }
    oval(const Offset(9, -11), 3.1, 2, const Color(0x91ffffff));
    c.restore();
  }

  void _mountains(double hy, double view, bool sea, bool sweets) {
    final w = s.width;
    final peaks = [.73, .86, .677, .79, .91, .74, .81, .69, .86, .75];
    final rock = sweets ? const Color(0xffbc8aca) : const Color(0xff6394b9);
    for (var i = 0; i < peaks.length; i++) {
      final x = w * ((i - 1) * .162 + view * .21);
      final y = hy * (peaks[i] + (sea ? .047 : 0));
      final a = w * (.18 + .043 * cos(i * 3.5)), b = hy - y;
      if (x + a < 0 || x - a > w) continue;
      Offset pt(double dx, double dy) => Offset(x + a * dx, y + dy * b);
      final slope = Path()
        ..addPolygon([
          pt(-1, 1.03),
          pt(-.62, .61),
          pt(-.46, .56),
          pt(-.18, .21),
          pt(-.1, .17),
          pt(0, 0),
          pt(.12, .10),
          pt(.38, .52),
          pt(.48, .57),
          pt(.61, .73),
          pt(1, 1.04),
        ], true);
      _shade(slope, slope.getBounds(), [
        rock,
        Color.lerp(rock, const Color(0xfff4f5dc), .59)!,
      ]);
      poly([
        pt(0, 0),
        pt(.12, .10),
        pt(.38, .52),
        pt(.48, .57),
        pt(.61, .73),
        pt(.2, .52),
        pt(.22, .64),
        pt(-.08, .29),
      ], const Color(0x61ffedd1));
      if (!sea && b > hy * .23) {
        poly([
          pt(-.28, .34),
          pt(-.1, .17),
          pt(0, 0),
          pt(.12, .1),
          pt(.27, .34),
          pt(.12, .25),
          pt(.09, .34),
          pt(-.01, .22),
          pt(-.09, .37),
          pt(-.1, .27),
        ], const Color(0xdafffef1));
      }
    }
    for (var layer = 0; layer < 2; layer++) {
      final color = (sweets
          ? const [Color(0xffce84b4), Color(0xffde9fae)]
          : sea
          ? const [Color(0xff4da1b4), Color(0xff358e99)]
          : const [Color(0xff50a69b), Color(0xff388d71)])[layer];
      final ridge = Path()..moveTo(-w * .5, hy * 1.04);
      for (var i = -4; i <= 16; i++) {
        final x = w * (.102 * i + view * (.35 + .22 * layer));
        final y =
            hy *
            (.89 +
                .067 * layer +
                .066 * sin(1.34 * i + layer * 2.45) +
                .022 * sin(i * 4.4));
        ridge.quadraticBezierTo(x - w * .045, y - hy * .027, x, y);
      }
      ridge
        ..lineTo(w * 1.65, hy * 1.04)
        ..close();
      _shade(ridge, Rect.fromLTRB(0, hy * .78, w, hy * 1.04), [
        color,
        Color.lerp(color, const Color(0xfffff5cc), .46)!,
      ]);
    }
  }
}
