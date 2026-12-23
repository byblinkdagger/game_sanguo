import 'dart:math';
import 'package:flutter/material.dart';
import '../../world/treasures.dart';
import '../../domain/vault.dart';
import '../shared/widgets.dart';

const gemColors = [mint, Color(0xffbda2ff), amber, Color(0xffff8867)];
const glyphs = [
  [
    '    ggg    ',
    '   gwwwg   ',
    '   ggggg   ',
    '  ggggggg  ',
    ' ggggggggg ',
    ' ttttttttt ',
    ' twccccctt ',
    ' twccccctt ',
    ' ttttttttt ',
    ' ggggggggg ',
    ' rrrrrrrrr ',
  ],
  [
    '  ggggggg  ',
    ' gwwwwwwwg ',
    ' ggtttttgg ',
    '  twgggwt  ',
    '  twwgwwt  ',
    '  twgggwt  ',
    '  twwgwwt  ',
    '  twgggwt  ',
    ' ggtttttgg ',
    ' gcccccccg ',
    '  ggggggg  ',
  ],
  [
    '    ggg    ',
    '  ggtttgg  ',
    ' gtwwwcctg ',
    ' gtwwccctg ',
    'gtwwccctttg',
    'gtwcccctttg',
    'gtccccttttg',
    ' gtctttttg ',
    ' gtttttttg ',
    '  ggtttgg  ',
    '    ggg    ',
  ],
  [
    '    w  w   ',
    ' w  wgwc  w',
    ' wc wgcg wc',
    ' wccgcgcwcg',
    '  wccgcccgt',
    'w  ccgcctt ',
    ' wc gccgt  ',
    '  cccggt   ',
    '    gg     ',
    '   g       ',
    '  g        ',
  ],
];

class RelicIcon extends CustomPainter {
  final Relic relic;
  const RelicIcon(this.relic);
  @override
  void paint(Canvas c, Size size) {
    final unit = size.width / 11, paint = Paint()..isAntiAlias = false;
    final grid = glyphs[relic.index], color = gemColors[relic.index];
    for (var y = 0; y < grid.length; y++) {
      for (var x = 0; x < grid[y].length; x++) {
        final ch = grid[y][x];
        if (ch == ' ') continue;
        paint.color = switch (ch) {
          'g' => amber,
          'w' => cream,
          'r' => Colors.redAccent,
          't' => Color.lerp(color, ink, .45)!,
          _ => color,
        };
        c.drawRect(
          Rect.fromLTWH(x * unit, y * unit, unit + .15, unit + .15),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(RelicIcon old) => relic != old.relic;
}

Widget jewel(Relic r, double size) =>
    CustomPaint(size: Size.square(size), painter: RelicIcon(r));

class RelicBurst extends CustomPainter {
  final double t;
  final Relic r;
  final bool loot;
  RelicBurst(this.t, this.r, this.loot);
  @override
  void paint(Canvas c, Size size) {
    final color = gemColors[r.index];
    final paint = Paint()..isAntiAlias = false;
    final a = sin(t * pi).clamp(0.0, 1.0);
    void dot(double x, double y, double s, Color col) {
      paint.color = col.withAlpha((a * 250).round());
      c.drawRect(
        Rect.fromCenter(
          center: Offset(x.roundToDouble(), y.roundToDouble()),
          width: s,
          height: s,
        ),
        paint,
      );
    }

    c.translate(loot ? size.width * .5 : 525, loot ? size.height * .44 : 155);
    if (loot) {
      for (var i = -5; i <= 5; i++) {
        final h = 110 * a + 22 * sin(i * 3 + t * 6);
        c.drawRect(
          Rect.fromLTWH(i * 9, -h, 8, h + 48),
          paint..color = color.withAlpha((a * (100 - 14 * i.abs())).round()),
        );
      }
    }
    for (var i = 0; i < 24; i++) {
      final theta = 2 * pi * i / 24;
      final radius = 20 + t * (i.isEven ? 112 : 75);
      final col = i.isEven ? cream : color;
      if (loot) {
        dot(cos(theta) * radius, sin(theta) * radius, 4 + 3 * a, col);
        continue;
      }
      switch (r) {
        case Relic.seal:
          dot(cos(theta) * radius, sin(theta) * radius * .38 + 32, 8, col);
          dot((i % 6 - 3) * 14, -150 + t * 180 + (i ~/ 6) * 9, 8, color);
        case Relic.scroll:
          for (final dx in [-48, 0, 48]) {
            dot(dx + sin(i * .9 + (t * 5).floor()) * 13, i * 8 - 148, 10, col);
          }
        case Relic.mirror:
          for (final d in [-1, 1]) {
            dot((i - 12) * 8.0, (i - 12) * d * 5.0 + 22 - 44 * t, 9, col);
          }
        case Relic.fan:
          for (final d in [-1, 1]) {
            dot(i * d * 5.0, -i * 4 + 30 * sin(t * 6 + i * .13), 12, col);
            dot(i * d * 4.0, 20 - i * 2 + 30 * sin(t * 6 + i * .13), 7, amber);
          }
      }
    }
  }

  @override
  bool shouldRepaint(RelicBurst old) =>
      old.t != t || old.r != r || old.loot != loot;
}

class TreasureEffect extends StatelessWidget {
  final Vault vault;
  final double time;
  final bool fx;
  final bool critical;
  const TreasureEffect(
    this.vault,
    this.time,
    this.fx, {
    this.critical = false,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final loot = vault.glow == 3 || (vault.glow > 0 && !vault.unleashed);
    final r = loot ? vault.flash : vault.proc;
    if (!loot && (r == null || time >= .94)) return const SizedBox.shrink();
    final color = gemColors[r?.index ?? 2];
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (fx && !loot && vault.unleashed)
            CustomPaint(painter: RelicBurst(time, r!, true)),
          if (fx && (!loot || vault.glow == 3))
            CustomPaint(painter: RelicBurst(time, r ?? Relic.seal, loot)),
          Align(
            alignment: critical
                ? const Alignment(-.43, .03)
                : loot
                ? const Alignment(0, -.28)
                : const Alignment(.55, -.38),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: ink.withAlpha(235),
                border: Border.all(color: color, width: 2),
                boxShadow: fx && loot
                    ? [BoxShadow(color: color.withAlpha(100), blurRadius: 15)]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (r != null) ...[
                    jewel(r, loot ? 38 : 22),
                    const SizedBox(width: 9),
                  ],
                  if (r == null)
                    label('天命爆发 · 30 击伤害 +50%', 17, amber)
                  else if (!loot)
                    label(vault.unleashed ? '${r.move} ×2' : r.move, 15, color)
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        label(
                          '${vault.ranks[r.index] == 1 ? "奇珍现世" : "奇珍升星"} · ${r.name} ${vault.ranks[r.index]}★',
                          17,
                          color,
                        ),
                        label(r.effect(vault.ranks[r.index]), 13),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RelicButton extends StatelessWidget {
  final Vault vault;
  final ValueChanged<VoidCallback> act;
  const RelicButton(this.vault, this.act, {super.key});
  @override
  Widget build(BuildContext context) {
    final r = Relic.values[vault.active];
    final color = gemColors[r.index];
    return Tooltip(
      message: '下一击必定发动奇珍，追加伤害翻倍',
      child: Material(
        color: vault.ready ? const Color(0xff783e32) : ink.withAlpha(220),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: vault.ready ? amber : color),
          borderRadius: BorderRadius.circular(4),
        ),
        child: InkWell(
          onTap: vault.ready ? () => act(vault.unleash) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                jewel(r, 26),
                const SizedBox(width: 7),
                SizedBox(
                  width: 90,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      label(
                        vault.armed
                            ? '蓄势待发'
                            : vault.ready
                            ? '发动${r.move} ×2'
                            : '${r.move} ${vault.energy}/${Vault.capacity}',
                        13,
                        vault.ready ? amber : cream,
                      ),
                      const SizedBox(height: 3),
                      LinearProgressIndicator(
                        value: vault.energy / Vault.capacity,
                        color: color,
                        backgroundColor: panel,
                        minHeight: 4,
                      ),
                    ],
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
