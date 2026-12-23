import 'dart:math';
import 'package:flutter/material.dart';
import '../shared/widgets.dart';

/// Five-bit rows. Draw in logical battlefield coordinates, independent of fonts.
const _digits = [
  [14, 17, 19, 21, 25, 17, 14],
  [4, 12, 4, 4, 4, 4, 14],
  [14, 17, 1, 6, 8, 16, 31],
  [30, 1, 1, 14, 1, 1, 30],
  [2, 6, 10, 18, 31, 2, 2],
  [31, 16, 16, 30, 1, 1, 30],
  [14, 16, 16, 30, 17, 17, 14],
  [31, 1, 2, 4, 8, 8, 8],
  [14, 17, 17, 14, 17, 17, 14],
  [14, 17, 17, 15, 1, 1, 14],
];

class CriticalHit extends StatelessWidget {
  final int amount, percent;
  final bool counter, fx;
  final double time;
  const CriticalHit(
    this.amount,
    this.percent,
    this.time, {
    required this.counter,
    required this.fx,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final heavy = percent > 200 || counter;
    final progress = ((time - .25) / .69).clamp(0.0, 1.0);
    final pop = sin(min(1.0, progress * 3) * pi);
    final title = '${counter ? "破阵 · " : ""}暴击 $percent%';
    return Positioned(
      left: 422,
      top: fx ? 78 - progress * 30 : 64,
      width: 214,
      height: 86,
      child: IgnorePointer(
        child: Opacity(
          opacity: fx ? min(1.0, (1 - progress) * 5) : 1,
          child: Transform.scale(
            scale: fx ? 1 + .18 * pop : 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: '暴击伤害 $amount',
                    child: CustomPaint(
                      painter: _Impact(amount, heavy, fx ? progress : 1),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: heavy
                          ? const Color(0xff9c2159)
                          : const Color(0xff962c15),
                      border: Border.all(color: amber, width: 1.5),
                    ),
                    child: label('  $title  ', 14, cream),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Impact extends CustomPainter {
  final int amount;
  final bool heavy;
  final double progress;
  _Impact(this.amount, this.heavy, this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()..isAntiAlias = false;
    final hot = heavy ? const Color(0xffff578e) : const Color(0xffff7425);
    final light = heavy ? const Color(0xffffc5ed) : const Color(0xffffe049);
    canvas.translate(size.width / 2, 52);
    if (progress < .75) {
      for (int i = 0; i < 16; i++) {
        final angle = pi * i / 8;
        for (int j = 0; j < 4; j++) {
          final radius = 22 + progress * 50 + j * 4;
          final p = Offset(
            cos(angle) * radius * 1.55,
            sin(angle) * radius * .70,
          );
          canvas.drawRect(
            Rect.fromCenter(
              center: p,
              width: 6 - j.toDouble(),
              height: 6 - j.toDouble(),
            ),
            brush..color = j < 2 ? hot : light,
          );
        }
      }
    }
    final text = amount.toString();
    final scale = min(heavy ? 6.0 : 5.0, 172 / (text.length * 6));
    canvas.scale(scale);
    canvas.skew(-.16, 0);
    final path = Path();
    for (var i = 0; i < text.length; i++) {
      final rows = _digits[text.codeUnitAt(i) - 48];
      for (int y = 0; y < 7; y++) {
        for (int x = 0; x < 5; x++) {
          if ((rows[y] & (16 >> x)) != 0) {
            path.addRect(
              Rect.fromLTWH(
                i * 6 + x - (text.length * 6 - 1) / 2,
                y - 3.5,
                1.02,
                1.02,
              ),
            );
          }
        }
      }
    }
    canvas.drawPath(
      path.shift(const Offset(0, .6)),
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ink,
    );
    canvas.drawPath(
      path,
      brush
        ..strokeWidth = 1.2
        ..color = ink,
    );
    canvas.drawPath(
      path.shift(const Offset(0, .52)),
      brush
        ..style = PaintingStyle.fill
        ..color = hot,
    );
    canvas.drawPath(
      path,
      brush
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, light, hot],
          stops: const [0, .5, 1],
        ).createShader(const Rect.fromLTWH(-1, -3.5, 2, 7)),
    );
  }

  @override
  bool shouldRepaint(_Impact old) =>
      amount != old.amount || progress != old.progress || heavy != old.heavy;
}
