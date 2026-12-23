import 'dart:math';
import 'package:flutter/material.dart';
import '../world/title.dart';
import 'shared/widgets.dart';

class LaunchScene extends StatelessWidget {
  final bool ready, failed;
  final VoidCallback onTap;
  const LaunchScene({
    super.key,
    required this.ready,
    required this.failed,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final tall = MediaQuery.sizeOf(context).aspectRatio < 1;
    return Scaffold(
      backgroundColor: ink,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/dusk.png',
              fit: BoxFit.cover,
              alignment: tall ? const Alignment(.7, 0) : Alignment.center,
              filterQuality: FilterQuality.medium,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    tall ? ink.withAlpha(195) : Colors.transparent,
                    Colors.transparent,
                    ink.withAlpha(225),
                  ],
                  stops: const [0, .57, 1],
                ),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 2200),
              builder: (context, t, _) => CustomPaint(painter: _Embers(t)),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, box) {
                  final size = min(
                    box.maxHeight * .18,
                    box.maxWidth * (tall ? .164 : .076),
                  );
                  return Stack(
                    children: [
                      Align(
                        alignment: tall
                            ? const Alignment(0, -.78)
                            : const Alignment(-.78, -.28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            sprite('crown', size * .4, amber),
                            Text(
                              gameTitle,
                              style: TextStyle(
                                fontSize: size,
                                letterSpacing: size * .06,
                                height: 1.3,
                                fontWeight: FontWeight.w900,
                                color: cream,
                                shadows: const [
                                  Shadow(color: ink, offset: Offset(3, 5)),
                                  Shadow(
                                    color: Color(0xffac482c),
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                            label(
                              '━   烽 火 江 山   ◆   闲 看 风 云   ━',
                              size * .22,
                              amber,
                            ),
                          ],
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, .86),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            label(
                              failed
                                  ? '准备失败 · 点击重试'
                                  : ready
                                  ? '轻触进入战场'
                                  : '整军备战中…',
                              14,
                              cream,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: min(box.maxWidth * .56, 300),
                              child: LinearProgressIndicator(
                                minHeight: 3,
                                value: failed
                                    ? 0
                                    : ready
                                    ? 1
                                    : null,
                                color: amber,
                                backgroundColor: panel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Embers extends CustomPainter {
  final double t;
  _Embers(this.t);
  @override
  void paint(Canvas c, Size size) {
    final rng = Random(184), p = Paint();
    for (int i = 0; i < 42; i++) {
      final x = (rng.nextDouble() + t * .09) % 1,
          y = (rng.nextDouble() + 1 - t * .26) % 1;
      final s = 1 + rng.nextInt(3).toDouble();
      c.drawRect(
        Rect.fromLTWH(x * size.width, y * size.height, s, s),
        p..color = amber.withAlpha((140 + 95 * sin(9 * t + i)).toInt()),
      );
    }
  }

  @override
  bool shouldRepaint(_Embers old) => old.t != t;
}
