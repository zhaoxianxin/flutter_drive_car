import 'dart:math';

import 'package:flutter/material.dart';

import 'game_model.dart';
import 'ride_pose.dart';

part 'scenery.dart';
part 'atmosphere.dart';
part 'roadside.dart';
part 'roadster.dart';
part 'fleet.dart';
part 'runners.dart';
part 'collectibles.dart';

class WorldTheme {
  const WorldTheme(
    this.name,
    this.caption,
    this.icon,
    this.ground,
    this.dark,
    this.accent,
  );
  final String name, caption;
  final IconData icon;
  final Color ground, dark, accent;
  static const all = [
    WorldTheme(
      '青草乐园',
      '和小树一起兜风',
      Icons.park_rounded,
      Color(0xffaede8c),
      Color(0xff69ac69),
      Color(0xff358f73),
    ),
    WorldTheme(
      '海边假日',
      '听海风轻轻唱歌',
      Icons.waves_rounded,
      Color(0xfff2d8a0),
      Color(0xff75c8c9),
      Color(0xff318fba),
    ),
    WorldTheme(
      '糖果小镇',
      '开进甜甜的梦里',
      Icons.icecream_rounded,
      Color(0xfff2c9dd),
      Color(0xffc88fc5),
      Color(0xffa46faf),
    ),
  ];
}

/// All scenery, collectibles, effects and the car use this same ground projection.
/// Model y=.76 is the car's axle/contact plane, regardless of screen dimensions.
class RoadProjection {
  RoadProjection(
    this.size,
    this.distance,
    this.steering, {
    this.preview = false,
  });
  final Size size;
  final double distance, steering;
  final bool preview;
  late final double bend =
      .192 * sin(distance * 1.52 + .55) + .034 * sin(distance * 2.7);
  late final double horizon = preview
      ? .245
      : .307 + .009 * sin(distance * 1.88);
  // A low, rolling crest changes the midground without displacing the axle.
  late final double grade = .167 * sin(distance * 2.09 + .27);
  late final double curve = .096 * sin(distance * 1.27 - .82);
  double center(double depth) {
    final ahead = (1 - depth / .79).clamp(-.38, 1.0);
    return size.width *
        (.5 +
            bend * ahead * ahead * (1.0 + .46 * (1 - ahead)) -
            curve *
                16 *
                max(0.0, ahead) *
                max(0.0, ahead) *
                (1 - ahead) *
                (1 - ahead) -
            steering * (.045 + .021 * depth));
  }

  double scale(double depth) {
    final t = depth.clamp(0.0, 1.4);
    return .079 + t * (.56 + .46 * t);
  }

  double halfWidth(double depth) =>
      size.width * (.018 + .566 * (scale(depth) - .079));
  double groundY(double depth) {
    final t = depth.clamp(0.0, 1.4);
    return size.height *
        (horizon +
            grade * t * (.76 - t) * (1 - t) +
            t * (.32 + .68 * t) * ((preview ? 1.01 : .978) - horizon));
  }

  Offset project(double x, double depth) =>
      Offset(center(depth) + x * halfWidth(depth) * .76, groundY(depth));
  Offset edge(double side, double depth) =>
      Offset(center(depth) + side * halfWidth(depth), groundY(depth));
}

class RoadPainter extends CustomPainter {
  RoadPainter({
    required this.game,
    required this.world,
    this.preview = false,
    Listenable? animation,
  }) : super(repaint: animation);
  final GameModel game;
  final WorldTheme world;
  final bool preview;
  late Canvas c;
  late Size s;
  late RoadProjection road;
  final brush = Paint()..isAntiAlias = true;
  void box(Rect r, Color color, [double radius = 0]) {
    brush
      ..shader = null
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), brush);
  }

  void oval(Offset p, double rx, double ry, Color color) {
    brush
      ..shader = null
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawOval(
      Rect.fromCenter(center: p, width: rx * 2, height: ry * 2),
      brush,
    );
  }

  void line(Offset a, Offset b, Color color, double width) {
    brush
      ..shader = null
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    c.drawLine(a, b, brush);
    brush.style = PaintingStyle.fill;
  }

  void poly(List<Offset> points, Color color) {
    final path = Path()..addPolygon(points, true);
    brush
      ..shader = null
      ..color = color
      ..style = PaintingStyle.fill;
    c.drawPath(path, brush);
  }

  void gradientBox(Rect r, List<Color> colors, double radius) {
    brush
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(r);
    c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), brush);
    brush.shader = null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    s = size;
    road = RoadProjection(size, game.distance, game.cameraX, preview: preview);
    c.save();
    c.clipRect(Offset.zero & size);
    final w = s.width, h = s.height;
    landscape();
    final objects = List<RoadItem>.of(game.items);
    if (preview) {
      objects.addAll([
        RoadItem(0, .38, ItemKind.coin),
        RoadItem(0, .53, ItemKind.coin),
        RoadItem(.72, .45, ItemKind.magnet),
        RoadItem(-.72, .62, ItemKind.cone),
      ]);
    }
    objects.sort((a, b) => a.y.compareTo(b.y));
    // Split at the axle so objects close to the camera correctly occlude the rear bumper.
    for (final item in objects.where((a) => a.y <= .76)) {
      drawItem(item);
    }
    final p = road.project(game.x, .76);
    final carWidth = min(w * (preview ? .23 : .263), h * (preview ? .34 : .15));
    vehicle(p, carWidth);
    if (game.transformed && game.formTime <= 3) {
      brush
        ..shader = null
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xffffe8a1);
      c.drawArc(
        Rect.fromCenter(
          center: p.translate(0, -carWidth * .4),
          width: carWidth * 1.5,
          height: carWidth * 1.6,
        ),
        -pi / 2,
        pi * 2 * game.formTime / 3,
        false,
        brush,
      );
      brush.style = PaintingStyle.fill;
    }
    if (game.shield > 0) {
      final bubble = Rect.fromCenter(
        center: p.translate(0, -carWidth * (.44 + .20 * RidePose(game).flight)),
        width: carWidth * (game.form == VehicleForm.plane ? 1.91 : 1.5),
        height: carWidth * (1.56 + .043 * sin(game.rideTime * 4)),
      );
      brush
        ..shader = RadialGradient(
          colors: const [
            Color(0x0576ddff),
            Color(0x4576ddff),
            Color(0x99ddffff),
          ],
        ).createShader(bubble)
        ..color = Colors.white;
      c.drawOval(bubble, brush);
      brush.shader = null;
      brush
        ..color = const Color(0xffe3ffff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      c.drawArc(
        bubble.deflate(4),
        3.7 + sin(game.rideTime * 2) * .34,
        1.2,
        false,
        brush,
      );
      brush.style = PaintingStyle.fill;
    }
    if (game.magnetTime > 0) {
      for (var i = 0; i < 3; i++) {
        final pulse = (game.rideTime * .7 + i / 3) % 1;
        brush
          ..color = const Color(0xffed8da9).withValues(alpha: (1 - pulse) * .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        c.drawOval(
          Rect.fromCenter(
            center: p,
            width: carWidth * (1.2 + pulse * 2.8),
            height: carWidth * (.5 + pulse * .9),
          ),
          brush,
        );
      }
      brush.style = PaintingStyle.fill;
    }
    for (final item in objects.where((a) => a.y > .76)) {
      drawItem(item);
    }
    for (final particle in game.sparks) {
      final age = 1 - particle.life;
      final point = road
          .project(particle.x, particle.y)
          .translate(0, -carWidth * (particle.shard ? .19 : .33) * (1 - age));

      final color = Color(particle.color)
          .withValues(alpha: particle.life.clamp(0, 1));
      if (particle.shard) {
        c.save();
        c.translate(point.dx, point.dy);
        c.rotate(particle.vx * age * 4);
        c.scale(.45 + .55 * cos(particle.vx * age * 6).abs(), 1);
        final r = (4 + particle.life * 5) * road.scale(particle.y);
        poly([
          Offset(-r, -r * .5),
          Offset(r * .8, -r),
          Offset(r, r * .5),
          Offset(-r * .5, r),
        ], color);
        c.restore();
      } else {
        if (particle.vx.abs() > .88) {
          _star(point, carWidth * .061 * particle.life, color, tips: 4);
        } else {
          oval(point, 2.4 * particle.life, 3 * particle.life, color);
        }
      }
    }
    for (final reward in game.rewards) {
      final at = road
          .project(reward.x, reward.y)
          .translate(0, -carWidth * .66 - (1 - reward.life) * 42);
      final text = rewardLabels.putIfAbsent(
        reward.value,
        () => TextPainter(
          text: TextSpan(
            text: '+${reward.value}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xfffff2b0),
              shadows: [
                Shadow(
                  color: Color(0x885a733d),
                  blurRadius: 3,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
      );
      c.save();
      c.translate(at.dx, at.dy);
      c.scale(min(1.0, reward.life * 5));
      text.paint(c, Offset(-text.width / 2, 0));
      c.restore();
    }
    if (!preview) dashboard();
    c.restore();
  }

  static final rewardLabels = <int, TextPainter>{};
  void pulseRing(Offset p, double width) {
    final progress = game.transition > 0
        ? RidePose(game).morph
        : 1 - game.impact / .4;
    final t = progress.clamp(0.0, 1.0);
    brush
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xffffdfa0).withValues(alpha: 1 - t);
    c.drawOval(
      Rect.fromCenter(
        center: p.translate(0, -width * .3),
        width: width * (1 + t * 2),
        height: width * (.8 + t * 1.2),
      ),
      brush,
    );
    brush.style = PaintingStyle.fill;
    if (game.transition > 0) {
      for (var i = 0; i < 7; i++) {
        final a = i * pi * 2 / 7 + game.motion * .1;
        final at = p.translate(
          cos(a) * width * (.5 + t * .7),
          -width * .4 + sin(a) * width * (.5 + t * .7),
        );
        final r = width * .055 * (1 - t);
        poly([
          for (var n = 0; n < 8; n++)
            Offset(
              at.dx + cos(n * pi / 4) * (n.isEven ? r : r * .35),
              at.dy + sin(n * pi / 4) * (n.isEven ? r : r * .35),
            ),
        ], const Color(0xffffefae));
      }
    }
  }

  void motionTrail(Offset p, double width) {
    // Runners leave dust only at push-off, not a continuous exhaust trail.
    final running =
        game.form == VehicleForm.dinosaur || game.form == VehicleForm.peppa;
    for (var i = 0; !running && i < 8; i++) {
      final t = (game.motion * .16 + i / 8) % 1;
      final side = i.isEven ? -1.0 : 1.0;
      final at = p.translate(
        side *
                width *
                (game.form == VehicleForm.plane
                    ? .74 + .10 * t
                    : .35 + t * .45) -
            game.lean * width * t,
        width * ((game.form == VehicleForm.plane ? -.52 : .025) + t * .94),
      );
      final color = switch (game.form) {
        VehicleForm.plane => const Color(0xffedfaff),
        VehicleForm.tank => const Color(0xffe8dfb7),
        VehicleForm.dinosaur => const Color(0xffb9e9a3),
        VehicleForm.peppa => const Color(0xfff9bdd9),
        VehicleForm.car => const Color(0xffe5eada),
      };
      if (game.form == VehicleForm.plane) {
        line(
          at,
          at.translate(0, width * .2),
          color.withValues(alpha: (1 - t) * .55),
          max(1, width * .045 * (1 - t)),
        );
      } else {
        oval(
          at,
          width * (.025 + t * .05),
          width * (.02 + t * .025),
          color.withValues(alpha: (1 - t) * .4),
        );
      }
    }
    if (game.speed > .28) {
      for (var i = 0; i < 8; i++) {
        final t = (game.distance * .6 + i / 8) % 1;
        final side = i.isEven ? -1.0 : 1.0;
        final at = road.edge(side * 1.11, .48 + t * .5);
        line(
          at,
          at.translate(side * s.width * .01, s.height * .025 * road.scale(t)),
          const Color(0xfff7ffe8).withValues(alpha: t * .45),
          1.3,
        );
      }
    }
  }

  void candy(Offset p, double r, int i) {
    _glow(p.translate(-r * .2, 0), r * 1.17, r * .28, const Color(0x88623868));
    line(p, p.translate(0, -r * 1.5), const Color(0xfffff8de), max(1, r * .15));
    final center = p.translate(0, -r * 1.7);
    final rect = Rect.fromCircle(center: center, radius: r * .85);
    brush
      ..color = Colors.white
      ..shader = RadialGradient(
        center: const Alignment(.4, -.55),
        radius: .93,
        colors: i.isEven
            ? const [Color(0xffffcbca), Color(0xfffa6c94), Color(0xffcc437a)]
            : const [Color(0xffcffafa), Color(0xff67cfe5), Color(0xff547ec8)],
      ).createShader(rect);
    c.drawOval(rect, brush);
    brush.shader = null;
    final swirl = Path()..moveTo(center.dx, center.dy);
    for (var j = 1; j <= 32; j++) {
      final a = j * pi / 9 + i * .4 + game.rideTime * (i.isEven ? .62 : -.52);
      final pos = center + Offset.fromDirection(a, r * .02 * j);
      swirl.lineTo(pos.dx, pos.dy);
    }
    brush
      ..color = const Color(0xfffff7da)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(.65, r * .119);
    c.drawPath(swirl, brush);
    brush.style = PaintingStyle.fill;
    oval(
      center.translate(r * .35, -r * .47),
      r * .155,
      r * .085,
      const Color(0xccffffff),
    );
  }

  void beachUmbrella(Offset p, double r, int i) {
    oval(p, r, r * .24, const Color(0x247e7854));
    line(p, p.translate(0, -r * 1.5), const Color(0xffb58c5a), max(1, r * .1));
    final path = Path()
      ..moveTo(p.dx - r, p.dy - r)
      ..quadraticBezierTo(p.dx, p.dy - r * 2.7, p.dx + r, p.dy - r)
      ..close();
    brush
      ..shader = null
      ..color = i.isEven ? const Color(0xfff3b16e) : const Color(0xfffff0c8);
    c.drawPath(path, brush);
    poly([
      p.translate(-r * .27, -r),
      p.translate(0, -r * 1.85),
      p.translate(r * .27, -r),
    ], const Color(0xffec8f7e));
  }

  void dashboard() {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(0, h * .855)
      ..quadraticBezierTo(w * .5, h * .765, w, h * .855)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    brush
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff455d6e), Color(0xff243a4c), Color(0xff152638)],
      ).createShader(Rect.fromLTWH(0, h * .8, w, h * .2))
      ..color = Colors.white;
    c.drawPath(path, brush);
    brush.shader = null;
    final rim = Path()
      ..moveTo(0, h * .855)
      ..quadraticBezierTo(w * .5, h * .765, w, h * .855);
    brush
      ..color = const Color(0xff9cc6ce)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;
    c.drawPath(rim, brush);
    brush.style = PaintingStyle.fill;
    final r = min(w * .092, h * .051);
    for (final left in [true, false]) {
      final at = Offset(w * (left ? .165 : .835), h * .91);
      oval(at.translate(0, 2), r * 1.13, r * 1.13, const Color(0xff0e2231));
      oval(at, r * 1.07, r * 1.07, const Color(0xff90aab4));
      oval(at, r, r, const Color(0xff132938));
      final value = left
          ? (game.moving || game.state == PlayState.paused
                ? game.speedFraction
                : 0.0)
          : game.time / 90;
      final color = left ? const Color(0xff61ede1) : const Color(0xffffc564);
      final dial = Rect.fromCircle(center: at, radius: r * .81);
      brush
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * .115
        ..color = const Color(0xff3b5261);
      c.drawArc(dial, pi * .77, pi * 1.46, false, brush);
      brush.color = color;
      c.drawArc(dial, pi * .77, pi * 1.46 * value, false, brush);
      brush.style = PaintingStyle.fill;
      for (var i = 0; i <= 12; i++) {
        final direction = Offset.fromDirection(pi * (.77 + i * 1.46 / 12));
        line(
          at + direction * r * .68,
          at + direction * r * (i % 3 == 0 ? .45 : .58),
          const Color(0xffddeeff),
          i % 3 == 0 ? 1.6 : 1,
        );
      }
      line(
        at,
        at + Offset.fromDirection(pi * (.77 + value * 1.46), r * .65),
        const Color(0xffff7955),
        r * .08,
      );
      oval(at, r * .133, r * .133, Colors.white);
      final mark = at.translate(0, r * .45);
      brush
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .055;
      c.drawArc(
        Rect.fromCircle(center: mark, radius: r * .17),
        left ? pi : 0,
        left ? pi : pi * 2,
        false,
        brush,
      );
      brush.style = PaintingStyle.fill;
      line(
        mark,
        mark.translate(left ? r * .085 : 0, -r * .095),
        color,
        r * .05,
      );
      if (!left) {
        line(
          mark.translate(-r * .05, -r * .239),
          mark.translate(r * .05, -r * .239),
          color,
          r * .045,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant RoadPainter oldDelegate) => true;
}

class WheelPainter extends CustomPainter {
  WheelPainter(this.angle, {this.color = const Color(0xff38685e)});
  final double angle;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.translate(s.width / 2, s.height / 2);
    c.rotate(angle);
    final r = s.width * .38;
    var p = Paint()
      ..isAntiAlias = true
      ..color = const Color(0x33234349)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * .12;
    c.drawCircle(const Offset(0, 3), r, p);
    p
      ..color = Colors.white
      ..shader = LinearGradient(
        colors: [
          Color.lerp(color, Colors.white, .33)!,
          color,
          const Color(0xff244c55),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r))
      ..strokeWidth = s.width * .105;
    c.drawCircle(Offset.zero, r, p);
    p.shader = null;
    p
      ..strokeWidth = s.width * .022
      ..color = const Color(0xffffc359);
    c.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: r),
      -pi * .54,
      pi * .08,
      false,
      p,
    );
    p
      ..color = color
      ..strokeWidth = s.width * .08
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(-r * .85, -r * .3), Offset.zero, p);
    c.drawLine(Offset(r * .85, -r * .3), Offset.zero, p);
    c.drawLine(Offset(0, r), Offset.zero, p);
    p
      ..style = PaintingStyle.fill
      ..color = const Color(0xffffd58a);
    c.drawCircle(Offset.zero, s.width * .145, p);
    p.color = const Color(0xffe3a852);
    c.drawCircle(const Offset(0, 2), s.width * .075, p);
    p.color = const Color(0xffffe9ae);
    c.drawCircle(Offset.zero, s.width * .07, p);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant WheelPainter oldDelegate) =>
      angle != oldDelegate.angle || color != oldDelegate.color;
}
