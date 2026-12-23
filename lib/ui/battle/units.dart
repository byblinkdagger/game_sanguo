import 'formations.dart';
import 'critical_hit.dart';
import '../../world/treasures.dart';
import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import 'dart:math';
import '../../world/generals.dart';
import '../../world/campaign.dart';
import 'techniques.dart';

class Units extends StatelessWidget {
  static const scale = .92;
  Widget scaled(Widget child) => Transform.scale(
    scale: scale,
    alignment: Alignment.bottomCenter,
    child: child,
  );
  final Game g;
  final double t;
  final int? enemyPortrait;
  const Units(this.g, this.t, {this.enemyPortrait, super.key});
  @override
  Widget build(BuildContext context) {
    final era = eraFor(g.stage);

    final fx = g.build.fx;
    final attack = g.sequence % 3;
    final skill = g.special;
    final form = g.lastBond?.$4 ?? Formation.fire;
    final caster = g.team.indexOf(g.artist);
    final arc = sin(pi * t);
    final lunge = fx ? sin(pi * min(1.0, t * 1.65)) : 0.0;
    final recoil = fx ? sin(pi * max(0.0, (t - .28) / .72)) : 0.0;
    Widget unit(int i, double x, double size, bool enemy, {int rank = 0}) {
      if (!enemy && rank == 0 && g.mount > 0) {
        return Positioned(
          left: x - 28,
          bottom: 28,
          child: scaled(
            SizedBox(
              width: 144,
              height: 144,
              child: Stack(
                children: [
                  Positioned(
                    left: 30,
                    bottom: 46 + arc * 5,
                    child: ClipRect(
                      child: Align(
                        heightFactor: .79,
                        alignment: Alignment.topCenter,
                        child: sprite('u$i', 84),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Image.asset(
                      'assets/ride${g.mount}_${fx ? (t * 4).floor() % 4 : 0}.png',
                      width: 144,
                      height: 108,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    left: 55,
                    bottom: 38 + arc * 4,
                    child: Container(width: 16, height: 20, color: ink),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final offset = !g.tower.trial || enemy || rank == 0
          ? Offset.zero
          : switch (g.tower.stance) {
              Stance.spear =>
                rank == 1 ? const Offset(-26, 65) : const Offset(65, -9),
              Stance.wings =>
                rank == 1 ? const Offset(10, 44) : const Offset(14, 78),
              Stance.line => Offset.zero,
            };
      final leap = attack == 1 && !enemy && rank == 0;
      return Positioned(
        left: x + offset.dx,
        bottom:
            offset.dy +
            34 +
            (enemy
                ? recoil * 8
                : leap
                ? lunge * 42
                : arc * 4),
        child: Transform.rotate(
          angle: enemy ? recoil * .14 : lunge * .13,
          alignment: Alignment.bottomCenter,
          child: scaled(
            Transform.flip(flipX: enemy, child: sprite('u$i', size)),
          ),
        ),
      );
    }

    return Stack(
      children: [
        for (int i = g.team.length - 1; i >= 0; i--)
          unit(
            portrait(g.team[i]),
            285 -
                i * 102 +
                lunge *
                    (i == 0 && !skill && attack != 2
                        ? (g.mount > 0 ? 84 : 112)
                        : 18),
            90,
            false,
            rank: i,
          ),
        unit(
          enemyPortrait ??
              (g.tower.active
                  ? g.tower.portrait
                  : g.boss
                  ? 10 + g.stage % 2
                  : 9 + era),
          462 + recoil * 24,
          g.boss ? 124 : 92,
          true,
        ),
        if (fx && t < .92)
          CustomPaint(
            size: Size.infinite,
            painter: Blow(t, skill, attack, g.defeated),
          ),
        if (fx && skill && t < .96)
          CustomPaint(size: Size.infinite, painter: FormationPainter(form, t)),
        if (skill && t < .94)
          Positioned(
            top: caster >= 0 ? 76 : 49,
            left: 215,
            child: ColoredBox(
              color: ink.withAlpha(230),
              child: label(
                '  ${g.lastBond?.$1 ?? "战法"} · ${form.name}  ',
                15,
                mint,
              ),
            ),
          ),
        if (fx && caster >= 0 && t < .95)
          CustomPaint(
            size: Size.infinite,
            painter: TechniquePainter(g.artist, t, 340 - caster * 102.0),
          ),
        if (caster >= 0 && t < .94)
          Positioned(
            top: 49,
            left: 247,
            child: ColoredBox(
              color: ink.withAlpha(220),
              child: label(
                '  ${heroes[g.artist]} · ${generals[g.artist].skill}  ',
                16,
                amber,
              ),
            ),
          ),
        if (t > .25 && t < .94 && g.hit > 0 && g.critical)
          CriticalHit(g.hit, g.critPercent, t, counter: g.lastCounter, fx: fx)
        else if (t > .25 && t < .94 && g.hit > 0)
          Positioned(
            left: 490 + t * 40,
            bottom: 128 + t * 68,
            child: ColoredBox(
              color: ink.withAlpha(200),
              child: label(
                '${g.lastCounter ? "破阵 " : ""}-${g.hit}',
                g.lastCounter ? 22 : 19,
                skill ? amber : cream,
              ),
            ),
          ),
      ],
    );
  }
}

class Blow extends CustomPainter {
  final double t;
  final bool skill, kill;
  final int style;
  Blow(this.t, this.skill, this.style, this.kill);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    void pixel(double x, double y, double w, double h, Color color) =>
        canvas.drawRect(
          Rect.fromLTWH(x.roundToDouble(), y.roundToDouble(), w, h),
          Paint()..color = color,
        );
    if (!skill && style == 2 && t < .5) {
      for (int i = 0; i < 3; i++) {
        pixel(326 + t * 390, 140 + i * 16 - arcHeight(), 40, 4, mint);
      }
    } else if (!skill && t > .17 && t < .55) {
      for (int i = 0; i < 24; i++) {
        final a = t * 5 - i * .055;
        pixel(
          440 + sin(a) * 80,
          140 - cos(a) * 70,
          11 - i * .35,
          8,
          style == 1 ? mint : amber,
        );
      }
    }
    if (t < .32) return;
    final radius = (t - .32) * 132;
    for (int i = 0; i < 14; i++) {
      final x = 520 + cos(i * 2.4) * radius;
      final y = 150 + sin(i * 2.4) * radius;
      pixel(x, y, 7, 5, i.isEven ? amber : Colors.white);
      if (kill && i < 5) {
        pixel(
          530 + (i - 2) * radius,
          185 - sin((t - .32) * 5) * 72 + i * 4,
          8,
          10,
          amber,
        );
      }
    }
  }

  double arcHeight() => sin(t * 2 * pi) * 28;
  @override
  bool shouldRepaint(Blow old) => true;
}
