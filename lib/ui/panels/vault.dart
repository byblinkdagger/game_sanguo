import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/treasures.dart';
import '../battle/relic_fx.dart';
import '../shared/widgets.dart';

class VaultPanel extends StatelessWidget {
  final Game game;
  final ValueChanged<VoidCallback> act;
  const VaultPanel(this.game, this.act, {super.key});

  Widget card(Relic r) {
    final v = game.vault, i = r.index;
    final rank = v.ranks[i], active = v.active == i, color = gemColors[i];
    return Container(
      height: 70,
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: active ? Color.lerp(panel, color, .12) : panel,
        border: Border.all(
          color: active ? color : const Color(0xff504459),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          jewel(r, 40),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(
                    '${r.name}  ${"★" * rank}${v.unread.contains(i) ? "  新" : ""}',
                    16,
                    color,
                  ),
                  label('${r.move} · ${r.effect(rank.clamp(1, 3))}', 13),
                ],
              ),
            ),
          ),
          button(
            rank == 0
                ? '未得'
                : active
                ? '佩戴中'
                : '佩戴',
            rank == 0 ? null : () => act(() => v.equip(i)),
            active: active,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = game.vault;
    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 550;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: label(
                '图鉴 ${v.found}/4   ·   ${v.complete ? "天命爆发" : "奇珍保底"}还差 ${v.remaining} 点   ·   驻守 ${v.farmKills}/40',
                15,
                amber,
              ),
            ),
            if (narrow)
              for (final r in Relic.values) card(r)
            else
              for (int row = 0; row < 2; row++)
                Row(
                  children: [
                    for (final r in Relic.values.skip(row * 2).take(2))
                      Expanded(child: card(r)),
                  ],
                ),
            label('首领 +1 · 驻守40杀 +1 · 试炼 +2 · 试炼精英必出', 12, mint),
            label('仅佩戴一件，蓄满 12 击后点击战场奇珍，下一击必定发动且追加伤害翻倍。', 12),
          ],
        );
      },
    );
  }
}
