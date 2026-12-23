import 'package:flutter/material.dart';
import 'dart:math';
import '../shared/widgets.dart';

// Draw each technique on a 4-pixel grid. The origin tracks the caster's formation slot.
class TechniquePainter extends CustomPainter {
  final int id;
  final double t, origin;
  TechniquePainter(this.id, this.t, this.origin);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final brush = Paint();
    final p = sin(pi * t);
    final f = min(1.0, t * 1.85);
    final x = origin + (523 - origin) * f;
    const red = Color(0xffff6547),
        blue = Color(0xff87dbff),
        pink = Color(0xffff8bd6),
        violet = Color(0xffbe9fff);
    void dot(num a, num b, Color c, [double width = 6]) {
      brush.color = c.withValues(alpha: min(1.0, p * 2));
      canvas.drawRect(
        Rect.fromLTWH(
          (a / 4).round() * 4.0,
          (b / 4).round() * 4.0,
          width,
          width,
        ),
        brush,
      );
    }

    void ray(double a, double b, double c, double d, Color color) {
      final steps = max(1, ((a - c).abs() + (b - d).abs()) ~/ 4);
      for (int j = 0; j <= steps; j++) {
        dot(a + (c - a) * j / steps, b + (d - b) * j / steps, color);
      }
    }

    void ring(
      double a,
      double b,
      double r,
      Color c, {
      double ratio = 1,
      int sides = 60,
    }) {
      for (int j = 0; j < sides; j++) {
        final angle = j * 2 * pi / sides + 4 * t;
        dot(a + cos(angle) * r, b + sin(angle) * r * ratio, c);
      }
    }

    void crescent(double a, double b, double angle, Color c) {
      for (int j = 0; j < 36; j++) {
        final theta = angle - j * .065;
        dot(a + cos(theta) * 66, b + sin(theta) * 62, c, 12 - j * .25);
      }
    }

    switch (id) {
      case 0: // paired swords
        for (final side in [-1, 1]) {
          ray(x - 45, 140 + side * 45, x + 45, 140 - side * 45, amber);
          ray(x - 40, 140 + side * 45, x + 50, 140 - side * 45, cream);
          ring(origin, 148, 46 * p, mint, sides: 14);
        }
      case 1:
        crescent(480, 138, t * 6, mint);
        crescent(490, 138, t * 6 - .3, cream);
        for (int j = 0; j < 20; j++) {
          dot(x - j * 8, 145 + sin(j * .36 + t * 8) * 22, mint, 12 - j * .4);
        }
      case 2:
        for (int j = 0; j < 3; j++) {
          ring(x, 143, 18 + ((t * 92 + j * 20) % 65), amber, ratio: .62);
        }
      case 3:
        for (int j = 0; j < 7; j++) {
          final y = 94 + j * 15.0;
          final a = x + cos(j * 3 + t * 15) * 32;
          ray(a - 90, y + 23, a, y, blue);
          dot(a, y, cream, 10);
        }
      case 4:
        for (int j = 0; j < 5; j++) {
          final a = 424 + j * 40.0;
          final y = 35 + f * 98;
          ray(a, y, a, y + 55, amber);
          for (int k = 0; k < 5; k++) {
            ray(a + k * 4, y, a + k * 4, y + 28 - k, red);
          }
          dot(a + 9, y + 12, amber);
        }
      case 5:
        for (int j = 0; j < 4; j++) {
          final a = x - j * 18;
          ray(a - 28, 165, a + 14, 115, red);
          dot(a + 14, 115, cream, 9);
        }
        ring(x, 138, 40 * p, red, sides: 16);
      case 6:
        for (int j = 0; j < 3; j++) {
          ray(x - 120, 130 + j * 15, x + 24, 138, amber);
        }
        ray(x - 12, 116, x + 28, 138, red);
        ray(x - 12, 160, x + 28, 138, red);
      case 7:
        for (int j = 0; j < 24; j++) {
          final a = 410 + j * 9.0;
          final h = 20 + p * (64 + 35 * sin(j * 4 + t * 20));
          ray(a, 192, a + 16, 192 - h, red);
          ray(a, 192, a + 10, 192 - h * .65, amber);
          dot(a + 20, 182 - h, cream);
        }
      case 8:
        for (int j = 0; j < 8; j++) {
          final a = t * 4 + pi * j / 4;
          final b = a + pi / 4;
          ray(
            520 + cos(a) * 76,
            147 + sin(a) * 65,
            520 + cos(b) * 76,
            147 + sin(b) * 65,
            mint,
          );
          ray(
            520 + cos(a) * 62,
            147 + sin(a) * 52,
            520 - cos(a) * 62,
            147 - sin(a) * 52,
            blue,
          );
        }
      case 9:
        for (int j = 0; j < 3; j++) {
          crescent(518, 145, t * 9 + 2 * pi * j / 3, j == 0 ? red : violet);
        }
        ray(519, 46, 519, 205, cream);
      case 10:
        for (int j = 0; j < 12; j++) {
          final a = t * 6 + j * pi / 6;
          ring(520 + cos(a) * 64 * p, 145 + sin(a) * 55 * p, 9, pink, sides: 7);
        }
      case 11:
        for (int j = 0; j < 4; j++) {
          final a = x - 65 + j * 38;
          ray(a, 95, a + 32, 184, blue);
          ray(a + 4, 95, a + 36, 184, cream);
        }
      case 12:
        for (int j = 0; j < 10; j++) {
          final a = pi * j / 5 + t * 3;
          final r = 100 - 70 * f;
          ray(
            520 + cos(a) * r,
            140 + sin(a) * r,
            520 + cos(a) * (r + 28),
            140 + sin(a) * (r + 28),
            violet,
          );
        }
        ring(520, 140, 48, cream, sides: 20);
      case 13:
        for (int j = 0; j < 3; j++) {
          final r = 26 + j * 16.0;
          ring(520, 142, r, amber, ratio: .7, sides: 24);
        }
        ray(520, 72, 520, 210, mint);
        ray(440, 142, 600, 142, mint);
      case 14:
        for (int j = 0; j < 15; j++) {
          final y = 164 + sin(t * 15 + j) * 6;
          ray(x - j * 7, y, x - j * 7 + 5, y - 35 * p, red);
          dot(x - j * 7, y - 10, amber, 9);
        }
        ray(x - 80, 182, x + 20, 182, amber);
        ray(x + 20, 182, x + 45, 149, amber);
      case 15:
        final y = 140 - sin(f * pi) * 65;
        ray(x - 110, y - 10, x, y, amber);
        ray(x - 20, y - 14, x, y, cream);
        ray(x - 20, y + 10, x, y, cream);
        ring(520, 140, 62 - p * 42, red, sides: 28);
      case 16:
        for (int j = 0; j < 6; j++) {
          final a = x + 36 - j * 15;
          ray(a, 166, a + 45, 120, blue);
          dot(a - 6, 183 + 8 * sin(j + t * 15), amber, 12);
        }
      case 17:
        for (int j = 0; j < 9; j++) {
          final a = j * 2 * pi / 9 + t * 6;
          final r = 98 - 72 * p;
          ray(
            520 + cos(a) * r,
            140 + sin(a) * r * .7,
            520 + cos(a + .32) * (r + 22),
            140 + sin(a + .32) * (r + 22) * .7,
            mint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(TechniquePainter old) => true;
}
