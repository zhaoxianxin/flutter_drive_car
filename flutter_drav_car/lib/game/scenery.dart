part of 'road_painter.dart';

// Distant layers move with the heading. Everything attached to the ground
// (including lane paint) advances by exactly the same distance as pickups.
extension _Landscape on RoadPainter {
  void _fill(Path path, Color color) {
    brush
      ..style = PaintingStyle.fill
      ..color = color
      ..shader = null;
    c.drawPath(path, brush);
  }

  void _shade(
    Path path,
    Rect bounds,
    List<Color> colors, {
    bool across = false,
  }) {
    brush
      ..style = PaintingStyle.fill
      ..color = Colors.white
      ..shader = LinearGradient(
        begin: across ? Alignment.centerLeft : Alignment.topCenter,
        end: across ? Alignment.centerRight : Alignment.bottomCenter,
        colors: colors,
      ).createShader(bounds);
    c.drawPath(path, brush);
    brush.shader = null;
  }

  void _glow(Offset p, double rx, double ry, Color color) {
    final rect = Rect.fromCenter(center: p, width: rx * 2, height: ry * 2);
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(1, ry / rx);
    brush
      ..style = PaintingStyle.fill
      ..color = Colors.white
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(
            Rect.fromCircle(center: Offset.zero, radius: rect.width / 2),
          );
    c.drawCircle(Offset.zero, rx, brush);
    brush.shader = null;
    c.restore();
  }

  void landscape() {
    final w = s.width, h = s.height, hy = road.horizon * h;
    final sea = world == WorldTheme.all[1], sweets = world == WorldTheme.all[2];
    final view = road.bend - game.cameraX * .05;
    sky(hy, view, sea, sweets);
    final floor = Rect.fromLTRB(0, hy - 1, w, h);
    _shade(
      Path()..addRect(floor),
      floor,
      sea
          ? const [Color(0xff5ecad5), Color(0xff169bbb), Color(0xff097896)]
          : sweets
          ? const [Color(0xffffd7bc), Color(0xffec9ac6), Color(0xffbe83c1)]
          : const [Color(0xffc3e98b), Color(0xff83c65a), Color(0xff4d9842)],
    );
    fields(hy, view, sea, sweets);
    _landmark(
      Offset(w * (.20 + view * .52), hy + h * .018),
      min(w * .060, hy * .115),
      sea,
      sweets,
    );
    _asphalt(sea, sweets);
    _verges(sea, sweets);
    // Haze softens only the far end of the track.
    final mist = Rect.fromLTRB(0, hy - h * .022, w, hy + h * .085);
    _shade(Path()..addRect(mist), mist, const [
      Color(0x00fffade),
      Color(0x52fffade),
      Color(0x00fffade),
    ]);
    _finishLine();
  }

  void _landmark(Offset p, double r, bool sea, bool sweets) {
    if (r < 1) return;
    c.save();
    c.translate(p.dx, p.dy);
    c.scale(r / 20);
    if (sea) {
      oval(const Offset(0, 3), 42, 8, const Color(0xffa3e7e4));
      oval(const Offset(0, 1), 38, 7, const Color(0xffebc284));
      oval(const Offset(0, -1), 31, 6, const Color(0xff83be79));
    }
    _glow(const Offset(-7, 1), sweets ? 48 : 29, 6, const Color(0x7f354952));
    if (sweets) {
      for (final x in [-19.0, 19.0, 0.0]) {
        final top = x == 0 ? -57.0 : -36.0;
        gradientBox(Rect.fromLTRB(x - 10, top, x + 10, 0), const [
          Color(0xfffffbdd),
          Color(0xfff399bc),
        ], 4);
        poly([
          Offset(x - 13, top + 1),
          Offset(x, top - 24),
          Offset(x + 13, top + 1),
        ], const Color(0xff9966c6));
        poly([
          Offset(x, top - 24),
          Offset(x + 13, top + 1),
          Offset(x + 3, top + 1),
        ], const Color(0xffc29ce9));
        if (x == 0) {
          line(
            Offset(0, top - 24),
            Offset(0, top - 43),
            const Color(0xffaa604e),
            1.4,
          );
          poly([
            Offset(0, top - 43),
            Offset(16, top - 37 + sin(game.rideTime * 4) * 2.7),
            Offset(0, top - 32),
          ], const Color(0xffff596a));
          box(const Rect.fromLTRB(-6, -16, 6, 0), const Color(0xffa96081), 6);
        }
        oval(Offset(x, top - 24), 3, 3, const Color(0xffffdf6d));
        box(Rect.fromLTWH(x - 3, top + 7, 6, 10), const Color(0xff9c649e), 3);
      }
    } else {
      final body = Path()
        ..addPolygon(const [
          Offset(-16, 0),
          Offset(-9, -53),
          Offset(9, -53),
          Offset(16, 0),
        ], true);
      _shade(body, const Rect.fromLTWH(-16, -53, 32, 53), const [
        Color(0xfffffbde),
        Color(0xfffff9ec),
        Color(0xffb6bbc1),
      ], across: true);
      if (sea) {
        for (final y in [-38.0, -18.0]) {
          final b = 16 + y * .13;
          poly([
            Offset(-b, y),
            Offset(b, y),
            Offset(b + 1, y + 9),
            Offset(-b - 1, y + 9),
          ], const Color(0xffe8664d));
        }
        box(const Rect.fromLTWH(-9, -68, 18, 17), const Color(0xff385472), 2);
        box(const Rect.fromLTWH(-6, -66, 12, 11), const Color(0xffffe784), 1);
      }
      if (sea) {
        final reach = 95 * sin(game.rideTime * 1.14);
        final beam = Path()
          ..moveTo(0, -61)
          ..lineTo(reach, -70)
          ..lineTo(reach, -52)
          ..close();
        _fill(beam, const Color(0x46fff799));
        _glow(const Offset(0, -61), 19, 18, const Color(0xaaffdf70));
        line(
          const Offset(-12, -51),
          const Offset(12, -51),
          const Color(0xff34566c),
          2,
        );
      } else {
        for (final side in [-1.0, 1.0]) {
          box(
            Rect.fromLTWH(7 * side - 2, -27, 4, 7),
            const Color(0xff8d573c),
            2,
          );
        }
      }
      final y = sea ? -68.0 : -53.0;
      poly([
        Offset(-14, y),
        Offset(0, y - 13),
        Offset(14, y),
      ], const Color(0xffd94d38));
      box(const Rect.fromLTWH(-4, -13, 8, 13), const Color(0xff7b5850), 3);
      if (!sea) {
        c.translate(0, -46);
        c.rotate(.64 + game.rideTime * .56);
        for (var i = 0; i < 4; i++) {
          line(Offset.zero, const Offset(0, -36), const Color(0xff936443), 2.4);
          box(const Rect.fromLTWH(0, -36, 8, 25), const Color(0xfffffff0), 1.3);
          c.rotate(pi / 2);
        }
        oval(Offset.zero, 4, 4, const Color(0xffec8c4b));
      }
    }
    c.restore();
  }

  Path _strip(double a, double b, double start, double end, {int steps = 1}) {
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final p = road.edge(a, start + (end - start) * i / steps);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    for (var i = steps; i >= 0; i--) {
      final p = road.edge(b, start + (end - start) * i / steps);
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  void _asphalt(bool sea, bool sweets) {
    final w = s.width, h = s.height, hy = h * road.horizon;
    final rect = Rect.fromLTRB(0, hy, w, h);
    if (sea) {
      // The palms and parasols stand on sand along a narrow causeway.
      _fill(_strip(-1.82, 1.82, 0, 1, steps: 38), const Color(0xffabeadc));
      _fill(_strip(-1.765, 1.765, 0, 1, steps: 38), const Color(0xffffeed3));
      _fill(_strip(-1.712, 1.712, 0, 1, steps: 38), const Color(0xfff7d798));
    }
    _fill(
      _strip(-1.30, 1.30, 0, 1, steps: 38),
      sea
          ? const Color(0xffe6bc7c)
          : sweets
          ? const Color(0xffffcddb)
          : const Color(0xff9bd25d),
    );
    _fill(_strip(-1.115, 1.115, 0, 1, steps: 38), const Color(0x44343f45));
    _fill(_strip(-1.075, 1.075, 0, 1, steps: 38), const Color(0xfffff4db));
    _shade(
      _strip(-1, 1, 0, 1, steps: 42),
      rect,
      sweets
          ? const [Color(0xffaa9da7), Color(0xff796d86), Color(0xff4b4861)]
          : const [Color(0xff9ba9ae), Color(0xff647381), Color(0xff435261)],
    );
    for (final side in [-1.0, 1.0]) {
      _fill(
        _strip(side * .935, side * .953, 0, 1, steps: 36),
        const Color(0xfff8f5db),
      );
      _fill(_strip(side * .96, side, 0, 1, steps: 36), const Color(0x230b2230));
    }
    for (final x in [-.71, -.38, -.16, .16, .38, .71]) {
      _fill(
        _strip(x - .043, x + .043, .04, 1, steps: 24),
        const Color(0x0c152531),
      );
    }
    // Clip each segment at both limits, so the markings never jump at wrap.
    final base = (game.distance * 12).floor();
    for (var i = base - 12; i <= base + 1; i++) {
      final t = game.distance - i / 12;
      if (t > 1 || t < -.084) continue;
      for (final side in [-1.0, 1.0]) {
        if (t + .042 > 0) {
          _fill(
            _strip(side, side * 1.075, max(0, t), min(1, t + .042), steps: 2),
            sweets ? const Color(0xffeb6e9c) : const Color(0xffeb6750),
          );
        }
        if (t + .037 > 0) {
          _fill(
            _strip(
              side * .265,
              side * .29,
              max(0, t),
              min(1, t + .037),
              steps: 2,
            ),
            const Color(0xfff9f5dc),
          );
        }
      }
    }
    roadLight();
  }

  void _verges(bool sea, bool sweets) {
    final w = s.width, base = (game.distance * 9).floor();
    for (var i = base + 1; i >= base - 9; i--) {
      for (final side in [-1.0, 1.0]) {
        final t = game.distance - i / 9 + (side < 0 ? .047 : 0);
        if (t < .005 || t > 1) continue;
        final id = (i + (side < 0 ? 7 : 0)) % 13;
        final sc = road.scale(t);
        final p = road.edge(side * (1.47 + (sea ? .048 : .08) * (id % 3)), t);
        final r = w * (.097 + .010 * (id % 4)) * sc;
        if (!sea && t > .055 && i % 9 < 6) {
          final next = max(0.0, t - 1 / 9);
          _fence(
            road.edge(side * 1.33, t),
            road.edge(side * 1.33, next),
            w * .096 * sc,
            w * .096 * road.scale(next),
            sweets,
          );
        }
        if (p.dx > -r * 1.5 && p.dx < w + r * 1.5) {
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(
            (.041 + .021 * sin(id * 3.2)) *
                sin(game.rideTime * 1.84 + i * .77 + side),
          );
          c.translate(-p.dx, -p.dy);
          if (sweets) {
            candy(p, r, id);
          } else if (sea) {
            if (id % 3 == 1) {
              _palm(p, r);
            } else {
              beachUmbrella(p, r, id);
            }
          } else {
            _orchard(p, r, id);
          }
          c.restore();
        }
        final marker = road.edge(side * 1.147, t);
        if (marker.dx < -10 || marker.dx > w + 10) continue;
        final m = w * sc * .025;
        oval(
          marker.translate(-m * .32, 0),
          m * .94,
          m * .32,
          const Color(0x44394438),
        );
        gradientBox(
          Rect.fromLTRB(
            marker.dx - m * .41,
            marker.dy - 3.1 * m,
            marker.dx + m * .41,
            marker.dy,
          ),
          const [Color(0xffffffff), Color(0xffbcc7c6)],
          m * .22,
        );
        box(
          Rect.fromCenter(
            center: marker.translate(0, -2.24 * m),
            width: m * .83,
            height: m * .74,
          ),
          const Color(0xff38495a),
          m * .08,
        );
        oval(
          marker.translate(0, -m * 2.24),
          m * .19,
          m * .21,
          const Color(0xffffbb4a),
        );
        if (sea && t > .11) {
          final back = road.edge(side * 1.147, t - 1 / 9);
          line(
            marker.translate(0, -m * 1.6),
            back.translate(0, -w * road.scale(t - 1 / 9) * .04),
            const Color(0xffd9e3e1),
            max(.8, m * .42),
          );
        }
      }
    }
  }

  void _orchard(Offset p, double r, int id) {
    _glow(p.translate(-r * .47, 1), r * 1.64, r * .34, const Color(0x97446631));
    gradientBox(
      Rect.fromLTWH(p.dx - r * .15, p.dy - r * 1.4, r * .3, r * 1.44),
      const [Color(0xff704326), Color(0xffbb8451)],
      r * .09,
    );
    final crown = p.translate(0, -r * 1.73);
    if (id % 4 == 0) {
      for (var i = 0; i < 3; i++) {
        final pt = crown.translate(0, r * (1.2 - i * .58)),
            b = r * (.94 - i * .18);
        final path = Path()
          ..moveTo(pt.dx - b, pt.dy)
          ..quadraticBezierTo(pt.dx, pt.dy + b * .28, pt.dx + b, pt.dy)
          ..lineTo(pt.dx, pt.dy - 1.65 * b)
          ..close();
        _shade(path, Rect.fromCircle(center: pt, radius: b), const [
          Color(0xff215d50),
          Color(0xff579a58),
          Color(0xffaadf65),
        ], across: true);
      }
      return;
    }
    for (var i = 0; i < 3; i++) {
      final at = crown.translate(
        [-.41, .34, .06][i] * r,
        [.20, .11, -.47][i] * r,
      );
      final radius = r * [.72, .75, .80][i];
      final rect = Rect.fromCircle(center: at, radius: radius);
      brush
        ..color = Colors.white
        ..shader = RadialGradient(
          center: const Alignment(.5, -.65),
          radius: .87,
          colors: id % 3 == 1
              ? const [Color(0xffffe568), Color(0xffe99634), Color(0xffad5b39)]
              : const [Color(0xffc7ec65), Color(0xff67b947), Color(0xff267750)],
        ).createShader(rect);
      c.drawOval(rect, brush);
      brush.shader = null;
    }
    if (id.isOdd) {
      for (var i = 0; i < 3; i++) {
        final berry = crown.translate(
          r * (i - 1) * .54,
          r * (i.isEven ? .34 : -.21),
        );
        oval(berry, r * .11, r * .12, const Color(0xffff6544));
        oval(
          berry.translate(r * .025, -r * .05),
          r * .034,
          r * .027,
          const Color(0xffffddb2),
        );
      }
    }
  }

  void _palm(Offset p, double r) {
    final tip = p.translate(r * .24, -r * 2.3);
    line(p, tip, const Color(0xff97694c), r * .24);
    for (var i = 0; i < 7; i++) {
      final a = i * 2 * pi / 7;
      final dx = cos(a) * r * 1.42, dy = sin(a) * r * .8;
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..relativeQuadraticBezierTo(dx * .72, dy - r * .65, dx, dy + r * .36)
        ..relativeQuadraticBezierTo(
          -dx * .56,
          -dy - r * .22,
          -dx,
          -dy - r * .36,
        )
        ..close();
      _shade(
        path,
        path.getBounds(),
        i.isEven
            ? const [Color(0xff43c987), Color(0xff127f6b)]
            : const [Color(0xffcce756), Color(0xff50ae63)],
      );
    }
  }

  void _finishLine() {
    if (preview || game.time > 3.2) return;
    // Arrives at the axle exactly at time zero in both speed modes.
    final t = .76 * (1 - game.time / 3.2);
    for (var i = 0; i < 18; i++) {
      for (var j = 0; j < 2; j++) {
        _fill(
          _strip(
            -1 + i / 9,
            -1 + (i + 1) / 9,
            t + j * .019,
            t + (j + 1) * .019,
          ),
          (i + j).isEven ? const Color(0xfffdf9df) : const Color(0xff293541),
        );
      }
    }
    for (final side in [-1.0, 1.0]) {
      final p = road.edge(side * 1.08, t);
      final r = s.width * road.scale(t) * .09;
      line(p, p.translate(0, -r * 3.5), Colors.white, r * .095);
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 3; j++) {
          box(
            Rect.fromLTWH(
              p.dx + (side < 0 ? i - 4 : i) * r * .29,
              p.dy - r * (3.5 - j * .29),
              r * .295,
              r * .295,
            ),
            (i + j).isEven ? const Color(0xff223546) : Colors.white,
          );
        }
      }
    }
  }
}
