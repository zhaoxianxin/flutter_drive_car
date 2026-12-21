part of 'road_painter.dart';

extension _Roadside on RoadPainter {
  void fields(double horizon, double view, bool sea, bool sweets) {
    final w = s.width, h = s.height, clock = game.rideTime;
    if (sea) {
      _glow(
        Offset(w * (.77 + view * .13), horizon + h * .045),
        w * .18,
        h * .26,
        const Color(0xaffeecac),
      );
      final foam = Path(), blue = Path(), sparkle = Path();
      for (var i = 0; i < 103; i++) {
        final t = (i * .173 + game.distance * .039) % 1;
        final x =
            w *
            ((i * .618 + view * .2 + .018 * sin(i + clock * .89)) % 1.21 - .12);
        final y = horizon + t * t * h * .49;
        final width =
            w * (.015 + .092 * t) * (.83 + .28 * cos(clock * 1.5 + i));
        final wave = i.isEven ? blue : foam;
        wave
          ..moveTo(x, y)
          ..relativeQuadraticBezierTo(width * .5, -1 - 3 * t, width, 0)
          ..relativeQuadraticBezierTo(
            -width * .32,
            -.8 - t,
            -width * .81,
            .7 + 2 * t,
          )
          ..close();
        if (i < 34) {
          final x = w * (.77 + view * .13 + .11 * cos(i * 15.39) * t);
          final y = horizon + h * .25 * t * t;
          final len = width * (.74 + .33 * sin(clock * 2.3 + i));
          sparkle
            ..moveTo(x - len, y)
            ..relativeLineTo(len * 1.6, 0);
        }
      }
      _fill(foam, const Color(0xbfe6ffff));
      _fill(blue, const Color(0x4c04739d));
      _stroke(sparkle, const Color(0xb2fffdcf), 1.8);
      for (final side in [-1.0, 1.0]) {
        final r = w * (side < 0 ? .031 : .049);
        final p = Offset(
          w *
              (.5 +
                  side * .324 +
                  view * .43 +
                  (side < 0 ? .103 : 0) +
                  .026 * sin(clock * .25 + side)),
          horizon +
              h * (side < 0 ? .065 : .040) +
              r * .11 * sin(clock * 2.5 + side),
        );
        c.save();
        c.translate(p.dx, p.dy);
        c.scale(r / 20);
        oval(const Offset(1, 9), 24, 4, const Color(0x5c0a7891));
        line(
          const Offset(-29, 8),
          const Offset(4, 8),
          const Color(0xd5c3fffa),
          1.8,
        );
        c.rotate(.075 * sin(clock * 2.5 + side));
        final deck = Path()
          ..addPolygon(const [
            Offset(-22, 0),
            Offset(21, 0),
            Offset(12, 8),
            Offset(-15, 8),
          ], true);
        _shade(deck, deck.getBounds(), const [
          Color(0xffff9760),
          Color(0xffbc4232),
        ]);
        line(
          const Offset(0, -39),
          const Offset(0, 0),
          const Color(0xff7d6a4d),
          1.45,
        );
        final sail = Path()
          ..moveTo(-2, -38)
          ..quadraticBezierTo(-10, -18, -22, -4)
          ..lineTo(-2, -3)
          ..close();
        _shade(sail, sail.getBounds(), const [
          Color(0xfff9fbff),
          Color(0xfffcf4d1),
          Color(0xffe7ba7c),
        ], across: true);
        poly(const [
          Offset(2, -31),
          Offset(20, -3),
          Offset(2, -3),
        ], const Color(0xffffbf4e));
        c.restore();
      }
      return;
    }
    // Alternating strips of distant pasture with a parallax hedgerow.
    for (var i = 0; i < 6; i++) {
      final x = w * ((i * .236 + view * .63) % 1.48 - .24);
      final y = horizon + h * (.012 + (i % 3) * .017);
      final path = Path()
        ..moveTo(x - w * .32, y)
        ..quadraticBezierTo(
          x - w * .03,
          y - h * .043,
          x + w * .32,
          y + h * .026,
        )
        ..quadraticBezierTo(x - w * .09, y + h * .017, x - w * .32, y);
      _fill(path, sweets ? const Color(0x82fff4bc) : const Color(0x86fff388));
    }
    for (var i = 0; i < 38; i++) {
      final x = w * ((i * .037 + view * .6) % 1.22 - .11);
      final y = horizon + h * (.012 + .008 * cos(i * .34));
      final r = w * (.008 + .012 * (1 + sin(i * 15.6)));
      if ((x - road.center(.08)).abs() < w * .069) continue;
      oval(
        Offset(x, y),
        r,
        r * (sweets ? 1.45 : .86),
        sweets ? const Color(0x99ffb6ce) : const Color(0x8c52985e),
      );
      oval(
        Offset(x + r * .34, y - r * .26),
        r * .69,
        r * .61,
        sweets ? const Color(0xccfff4db) : const Color(0xcc9ec963),
      );
    }
    // Small clusters are anchored in world distance just like the cones.
    final base = (game.distance * 44).floor();
    final shade = Path(), bright = Path(), flowers = Path(), dots = Path();
    for (var i = base - 40; i <= base; i++) {
      for (final side in [-1.0, 1.0]) {
        final t = game.distance - i / 44 + (side > 0 ? .01 : 0);
        if (t < .04 || t > .91) continue;
        final p = road.edge(
          side * (1.25 + ((i * 37 + side * 9) % 29) * .071),
          t,
        );
        if (p.dx < -20 || p.dx > w + 20) continue;
        final r = road.scale(t) * w * (.02 + (i % 4) * .003);
        shade.addOval(
          Rect.fromCenter(center: p, width: 3.7 * r, height: r * .46),
        );
        for (var j = -1; j <= 1; j++) {
          final tip = p.translate(
            j * r * .58 + .25 * r * sin(clock * 2.3 + i),
            -r * (.7 + .26 * cos(j + i)),
          );
          if (!sweets) {
            bright
              ..moveTo(p.dx - r * .26, p.dy)
              ..lineTo(tip.dx, tip.dy)
              ..lineTo(p.dx + r * .26, p.dy)
              ..close();
          }
          if (i % 3 != 1) {
            final flower = Rect.fromCircle(
              center: tip,
              radius: r * (sweets ? .31 : .235),
            );
            (j == 0 ? flowers : dots).addOval(flower);
          }
        }
      }
    }
    _fill(shade, sweets ? const Color(0x38944781) : const Color(0x38396c29));
    _fill(bright, const Color(0xff65ad40));
    _fill(dots, sweets ? const Color(0xffffeffb) : const Color(0xfffffce6));
    _fill(flowers, sweets ? const Color(0xff9ceef1) : const Color(0xffffb633));
  }

  void roadLight() {
    final w = s.width;
    // Soft patches of sun and shade pass over the whole lane, not each
    // individual object. Clip to the road so the shoulders stay legible.
    c.save();
    c.clipPath(_strip(-1.073, 1.073, 0, 1, steps: 36), doAntiAlias: false);
    final near = (game.distance * 4).floor();
    for (var i = near - 4; i <= near; i++) {
      final t = game.distance - i / 4;
      final sc = road.scale(t);
      final p = road.edge((i.isEven ? -.7 : .62), t);
      _glow(
        p,
        w * sc * 1.42,
        s.height * (.038 + .09 * t),
        i.isEven ? const Color(0x50243654) : const Color(0x48fff2c7),
      );
    }
    // Fine broken aggregate. The same seed follows each pavement section.
    final a = Path(), b = Path(), row = (game.distance * 168).floor();
    for (var i = row - 150; i <= row - 24; i++) {
      final t = game.distance - i / 168;
      for (final j in [0, 1, 2]) {
        final pos = road.edge(
          ((i * 151 + j * 173 + i * j * 97) % 509) / 259 - .978,
          t,
        );
        final dx = (.25 + t * 1.32) * (.4 + ((i + 3 * j) % 7) * .16);
        (i.isEven ? a : b)
          ..moveTo(pos.dx, pos.dy)
          ..relativeLineTo(dx, t * .39);
      }
    }
    _stroke(a, const Color(0x32ffffff), .73);
    _stroke(b, const Color(0x34132b34), .68);
    c.restore();
  }

  void _fence(
    Offset p,
    Offset back,
    double height,
    double lastHeight,
    bool sweets,
  ) {
    for (final rise in [.29, .75]) {
      final a = p.translate(0, -height * rise),
          b = back.translate(0, -lastHeight * rise);
      final rail = Path()
        ..addPolygon([
          a,
          b,
          b.translate(0, lastHeight * .17),
          a.translate(0, height * .17),
        ], true);
      _fill(rail, sweets ? const Color(0xffcc6795) : const Color(0xffbb8052));
      line(a, b, const Color(0xffffe4ab), max(.55, height * .044));
    }
    gradientBox(
      Rect.fromLTRB(
        p.dx - height * .105,
        p.dy - height,
        p.dx + height * .105,
        p.dy + .05 * height,
      ),
      sweets
          ? const [Color(0xfffffaff), Color(0xfffd8ca9)]
          : const [Color(0xffffe8b1), Color(0xff935431)],
      height * .04,
    );
    oval(
      p.translate(0, -height),
      height * .098,
      height * .039,
      const Color(0xffffedc9),
    );
  }
}
