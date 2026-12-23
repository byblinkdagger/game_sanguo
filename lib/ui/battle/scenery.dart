import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/campaign.dart';

enum Weather { snow, rain, sparks, stars, leaves }

class Scenery {
  final String asset;
  final Weather weather;
  final Color accent;
  const Scenery(this.asset, this.weather, this.accent);
  factory Scenery.forGame(Game game) {
    final t = game.tower;
    if (t.active) {
      return Scenery(
        'tower',
        t.elite ? Weather.sparks : Weather.stars,
        t.elite ? const Color(0xffff9869) : const Color(0xff96ddff),
      );
    }
    final stage = game.stage;
    final field = 'field${eraFor(stage)}';
    const sand = Color(0xffffcf77);
    return switch (terrainFor(stage)) {
      Terrain.river => const Scenery(
        'river',
        Weather.sparks,
        Color(0xffffbd63),
      ),
      Terrain.pass => const Scenery('pass', Weather.snow, Color(0xffceeeff)),
      Terrain.rain => Scenery(field, Weather.rain, sand),
      Terrain.fire => Scenery(field, Weather.sparks, sand),
      Terrain.plain => Scenery(field, Weather.leaves, sand),
    };
  }
}

class Atmosphere extends CustomPainter {
  final Weather weather;
  final Animation<double> phase;
  final bool elite;
  Atmosphere(this.weather, this.phase, this.elite) : super(repaint: phase);
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(184);
    final brush = Paint();
    final t = phase.value;
    if (elite) {
      canvas.drawRect(
        Offset.zero & size,
        brush..color = const Color(0x44be3410),
      );
    }
    for (int i = 0; i < 52; i++) {
      final a = random.nextDouble(), b = random.nextDouble();
      final x = a * size.width;
      final y = b * size.height;
      final speed = i.isEven ? 1 : 2;
      final travel = (y + size.height * t * speed) % size.height;
      final drift = sin(2 * pi * (t + a)) * 22;
      void pixel(double dx, double dy, double w, double h, int color) {
        canvas.drawRect(
          Rect.fromLTWH(dx.roundToDouble(), dy.roundToDouble(), w, h),
          brush..color = Color(color),
        );
      }

      switch (weather) {
        case Weather.snow:
          pixel(x + drift, travel, 3, 3, 0xddffffff);
        case Weather.sparks:
          pixel(
            x + drift,
            size.height - travel,
            3,
            6,
            i.isEven ? 0xeaffb840 : 0xcfff5232,
          );
        case Weather.stars:
          pixel(x + drift, size.height - travel, 3, 3, 0xc67adfff);
        case Weather.leaves:
          if (i < 16) pixel(x + drift, travel, 6, 3, 0xbefa9d46);
        case Weather.rain:
          for (int k = 0; k < 4; k++) {
            pixel(
              x - k * 2,
              (y + t * size.height * 6) % size.height + k * 4,
              2,
              4,
              0x8065ceff,
            );
          }
      }
    }
  }

  @override
  bool shouldRepaint(Atmosphere old) =>
      old.weather != weather || old.elite != elite || old.phase != phase;
}
