part of 'road_painter.dart';

extension _Collectibles on RoadPainter {
  void drawItem(RoadItem item) {
    if (item.y < 0 || item.y > 1.17) return;
    final p = road.project(item.x, item.y);
    final size = s.width * road.scale(item.y);
    final phase = game.rideTime * 4.2 + (item.y - game.distance) * 3;
    switch (item.kind) {
      case ItemKind.coin:
        final radius = size * .053;
        _glow(p, radius * 1.09, radius * .30, const Color(0x9d24313f));
        _coin(
          p.translate(0, -radius * (1.36 + .14 * sin(phase))),
          radius,
          phase,
        );
      case ItemKind.cone:
        _cone(p, size * .132);
      default:
        _power(p, size * .157, item.kind);
    }
  }

  void _coin(Offset p, double radius, double phase) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(radius / 20);
    final face = .19 + .81 * cos(phase).abs();
    _glow(Offset.zero, 32, 32, const Color(0x93ffdf61));
    final edge = 3.8 * sin(phase);
    oval(Offset(-edge, 0), 20 * face, 20, const Color(0xffb86b1c));
    for (var i = 0; i < 6; i++) {
      final y = -13.5 + 5.5 * i;
      line(
        Offset(
          -edge + (edge.isNegative ? 1 : -1) * face * sqrt(400 - y * y),
          y,
        ),
        Offset(0, y),
        const Color(0xfffcb929),
        1.8,
      );
    }
    c.scale(face, 1);
    _ball(Offset.zero, 20, 20, const [
      Color(0xfffffadc),
      Color(0xffffda38),
      Color(0xfff3940b),
    ]);
    oval(Offset.zero, 16, 16, const Color(0xffbf6410));
    _ball(const Offset(0, 1), 15.3, 15.3, const [
      Color(0xffffe751),
      Color(0xffffb016),
      Color(0xfff9880c),
    ]);
    _star(const Offset(0, 1.7), 12.5, const Color(0xffcf7108));
    _star(Offset.zero, 12.5, const Color(0xfffff9a4));
    final glint = Offset.fromDirection(-1.1 + .64 * sin(phase), 17);
    _star(glint, 5.6 + 3.8 * cos(phase), Colors.white, tips: 4);
    c.restore();
  }

  void _cone(Offset p, double width) {
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(width / 100);
    _glow(const Offset(-10, 0), 78, 19, const Color(0xa0292b33));
    gradientBox(const Rect.fromLTWH(-50, -15, 100, 19), const [
      Color(0xff647078),
      Color(0xff243140),
    ], 6);
    final foot = Path()
      ..moveTo(-48, -12)
      ..lineTo(-38, -30)
      ..lineTo(38, -30)
      ..lineTo(48, -12)
      ..close();
    _shade(foot, foot.getBounds(), const [
      Color(0xffb64428),
      Color(0xffffb036),
    ]);
    oval(const Offset(0, -19), 38, 8, const Color(0xffbe482a));
    final body = Path()
      ..moveTo(-35, -20)
      ..lineTo(-9, -95)
      ..quadraticBezierTo(0, -99, 9, -95)
      ..lineTo(35, -20)
      ..quadraticBezierTo(0, -8, -35, -20)
      ..close();
    _shade(body, body.getBounds(), const [
      Color(0xffa33114),
      Color(0xfffc5521),
      Color(0xffffaf3d),
      Color(0xfff96920),
    ], across: true);
    c.save();
    c.clipPath(body);
    for (final y in [-78.0, -49.0]) {
      final band = Path()
        ..moveTo(-36, y)
        ..relativeQuadraticBezierTo(36, 10, 72, 0)
        ..relativeLineTo(0, 13)
        ..relativeQuadraticBezierTo(-36, 11, -72, 0)
        ..close();
      _shade(band, band.getBounds(), const [
        Color(0xffa5acb4),
        Color(0xfff5ecd8),
        Color(0xffffffff),
        Color(0xffe1deca),
      ], across: true);
    }
    line(
      const Offset(6, -93),
      const Offset(19, -22),
      const Color(0x57fffac9),
      4.4,
    );
    c.restore();
    oval(const Offset(0, -95), 9, 3, const Color(0xffffbc67));
    oval(const Offset(0, -95), 5, 1.9, const Color(0xffae4524));
    line(
      const Offset(-40, -10),
      const Offset(40, -10),
      const Color(0xffff9939),
      3,
    );
    c.restore();
  }

  void _power(Offset p, double width, ItemKind kind) {
    final color = switch (kind) {
      ItemKind.bubble => const Color(0xff30bdec),
      ItemKind.magnet => const Color(0xffff516b),
      ItemKind.plane => const Color(0xff379be8),
      ItemKind.tank => const Color(0xff8aba38),
      ItemKind.dinosaur => const Color(0xff2eb979),
      ItemKind.peppa => const Color(0xfffb896d),
      _ => const Color(0xffffb01f),
    };
    final t = game.rideTime * 3.3 + kind.index;
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(width / 100);
    _glow(Offset.zero, 64, 14, const Color(0x962c3242));
    _glow(const Offset(0, -13), 54, 22, color.withValues(alpha: .78));
    c.translate(0, -66 + 6 * sin(t));
    c.rotate(sin(t * .68) * .1);
    _glow(Offset.zero, 72, 72, color.withValues(alpha: .75));
    _ball(const Offset(0, 3), 50, 50, [
      Colors.white,
      color,
      Color.lerp(color, const Color(0xff182257), .56)!,
    ]);
    _ball(const Offset(0, -.5), 46.5, 46.5, [
      Colors.white,
      Color.lerp(color, Colors.white, .77)!,
      color,
    ]);
    if (isTransform(kind)) {
      final form = VehicleForm.values[kind.index - 4];
      drawForm(
        form,
        Offset(0, form == VehicleForm.plane ? 23 : 33),
        form == VehicleForm.plane ? 52 : 61,
        miniature: true,
      );
    } else if (kind == ItemKind.magnet) {
      final arc = Path()
        ..moveTo(-20, -19)
        ..lineTo(-20, 4)
        ..cubicTo(-20, 31, 20, 31, 20, 4)
        ..lineTo(20, -19);
      _stroke(arc, const Color(0xffb82349), 18);
      _stroke(arc.shift(const Offset(0, -3)), const Color(0xfffd4254), 15);
      for (final x in [-20.0, 20.0]) {
        gradientBox(Rect.fromLTWH(x - 9, -27, 18, 15), const [
          Colors.white,
          Color(0xff95d3ea),
          Color(0xff4580a1),
        ], 3);
        line(Offset(x + 3, -8), Offset(x + 3, 5), const Color(0xffff9c8e), 3);
      }
    } else if (kind == ItemKind.bubble) {
      final shield = Path()
        ..moveTo(0, -32)
        ..lineTo(27, -22)
        ..quadraticBezierTo(30, 17, 0, 32)
        ..quadraticBezierTo(-30, 17, -27, -22)
        ..close();
      _stroke(shield, Colors.white, 6);
      _shade(shield, shield.getBounds(), const [
        Color(0xff7ce9ec),
        Color(0xff1573bf),
      ]);
      poly(const [
        Offset(0, -28),
        Offset(22, -19),
        Offset(0, 26),
      ], const Color(0x8bdbffff));
    } else {
      c.rotate(sin(t) * .16);
      _star(const Offset(0, 4), 35, const Color(0xffe68325));
      _star(Offset.zero, 35, const Color(0xffffd127));
      _star(Offset.zero, 24, const Color(0xfffffa9b));
    }
    _stroke(
      Path()
        ..moveTo(-37, -14)
        ..quadraticBezierTo(-30, -36, -10, -39),
      const Color(0xdfffffff),
      5.2,
    );
    _star(
      Offset.fromDirection(t * .82, 48),
      9 + 4 * sin(t),
      Colors.white,
      tips: 4,
    );
    c.restore();
  }
}
