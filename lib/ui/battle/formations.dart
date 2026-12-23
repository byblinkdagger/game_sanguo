import 'dart:math';
import 'package:flutter/material.dart';
import '../../world/generals.dart';
import '../shared/widgets.dart';

class FormationPainter extends CustomPainter {
  final Formation form;
  final double t;
  const FormationPainter(this.form, this.t);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint();
    final fade = min(1.0, min(t * 9, (1 - t) * 5)).clamp(0.0, 1.0);
    void pixel(num x, num y, Color c, [double width = 6]) {
      paint.color = c.withValues(alpha: fade);
      canvas.drawRect(
        Rect.fromLTWH(
          (x / 3).round() * 3.0,
          (y / 3).round() * 3.0,
          width,
          width,
        ),
        paint,
      );
    }

    void line(double x, double y, double a, double b, Color c) {
      final count = max(1, ((x - a).abs() + (y - b).abs()) ~/ 3);
      for (int i = 0; i <= count; i++) {
        pixel(x + (a - x) * i / count, y + (b - y) * i / count, c);
      }
    }

    const ice = Color(0xff8adaff),
        pink = Color(0xffff90bb),
        red = Color(0xffff574a),
        violet = Color(0xffc0a1ff);
    final progress = (t * 1.8).clamp(0.0, 1.0);
    final x = 330 + progress * 201;
    switch (form) {
      case Formation.ship:
        final y = 176 + sin(12 * t) * 4;
        for (int j = 0; j < 12; j++) {
          final a = x - 112 + j * 11.0;
          line(a, y + 22, a + 12, y + 19 + cos(j + t * 20) * 4, ice);
          if (j < 4) continue;
          final height =
              36 +
              sin(j * 5 + t * 24) * 18 +
              22 * max(0.0, sin((t - .4) * pi * 2));
          line(a, y, a - 15, y - height, red);
          line(a + 4, y, a - 7, y - height * .7, amber);
          pixel(a - 24, y - height - 8, cream, 4);
        }
        for (int j = 0; j < 6; j++) {
          line(
            x - 81 + j * 3,
            y + j * 3,
            x + 39 - j * 5,
            y + j * 3,
            j == 0 ? amber : const Color(0xff472439),
          );
        }
        line(x + 15, y + 13, x + 54, y - 21, amber);
        line(x - 26, y, x - 26, y - 83, cream);
        for (int j = 0; j < 6; j++) {
          line(x - 28, y - 81 + j * 3, x - 65 + j * 5, y - 80 + j * 3, red);
        }
      case Formation.fire:
        for (int i = 0; i < 7; i++) {
          final f = (t * 1.8 - i * .08).clamp(0.0, 1.0);
          if (f == 1) continue;
          for (int j = 0; j < 7; j++) {
            pixel(
              335 + i * 19 + f * 130 - j * 6,
              12 + f * 187 - j * 9,
              j < 2 ? amber : Colors.deepOrange,
              13 - j.toDouble(),
            );
          }
        }
      case Formation.peach:
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 38; j++) {
            final angle = t * 7 + i * 2 * pi / 3 - j * .04;
            pixel(
              x + cos(angle) * 81,
              143 + sin(angle) * 69,
              [mint, amber, red][i],
              11 - j * .23,
            );
          }
        }
        for (int j = 0; j < 22; j++) {
          pixel(
            360 + j * 11 + cos(t * 9 + j) * 14,
            42 + (j * 33 + 160 * t) % 160,
            pink,
            5,
          );
        }
      case Formation.cavalry:
        for (int i = 0; i < 5; i++) {
          final a = x - 40 + i * 13;
          final y = 88 + 24.0 * i;
          line(a - 86, y + 24, a + 16, y, ice);
          line(a - 5, y - 6, a + 24, y, cream);
          line(a + 24, y, a + 5, y + 13, amber);
        }
      case Formation.stars:
        const stars = [
          Offset(407, 99),
          Offset(438, 68),
          Offset(480, 91),
          Offset(511, 87),
          Offset(554, 112),
          Offset(535, 161),
          Offset(485, 144),
        ];
        for (int j = 0; j < stars.length; j++) {
          if (t < .05 * j) break;
          final a = stars[j];
          if (j > 0) line(stars[j - 1].dx, stars[j - 1].dy, a.dx, a.dy, violet);
          final r = 10 + sin(j + t * 12) * 5;
          line(a.dx - r, a.dy, a.dx + r, a.dy, amber);
          line(a.dx, a.dy - r, a.dx, a.dy + r, cream);
        }
      case Formation.petals:
        for (int j = 0; j < 32; j++) {
          final a = j * 2.4 + t * 6;
          final r = (j % 5 + 1) * 18 * sin(pi * t);
          final dx = 515 + cos(a) * r, dy = 136 + sin(a) * r * .8;
          pixel(dx, dy, pink, 9);
          pixel(dx + 5, dy - 3, cream, 5);
        }
      case Formation.tide:
        for (int i = 0; i < 6; i++) {
          for (int j = 0; j < 26; j++) {
            final a = pi * 1.55 - j * .082;
            final r = 15 + j * 2.5;
            pixel(
              x + i * 20 - 64 + sin(a) * r,
              145 + cos(a) * r + sin(i + t * 8) * 14,
              j < 7
                  ? cream
                  : i.isEven
                  ? ice
                  : Colors.blueAccent,
              9,
            );
          }
        }
      case Formation.blades:
        for (int i = 0; i < 5; i++) {
          final dx = 452 + i * 32.0;
          final y = 72 + min(1.0, max(0.0, t * 3 - i * .21)) * 115;
          line(dx - 16, y - 76, dx, y, amber);
          line(dx - 10, y - 76, dx + 6, y, cream);
          line(dx - 25, y - 60, dx + 7, y - 66, red);
        }
    }
  }

  @override
  bool shouldRepaint(FormationPainter old) => old.t != t || old.form != form;
}
