import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/treasures.dart';
import '../shared/widgets.dart';
import '../battle/relic_fx.dart';

class TrialDraft extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final bool narrow;
  const TrialDraft(this.g, this.act, {this.narrow = false, super.key});
  @override
  Widget build(BuildContext context) {
    final t = g.tower;
    final loot = g.vault.glow == 3 ? g.vault.flash : null;
    final rank = loot == null ? 0 : g.vault.ranks[loot.index];
    final formation = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            sprite('u${t.portrait}', 56),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    label('第 ${t.floor} 层  ·  ${t.guardian}', 16, amber),
                    label('${t.defense.name} · ${t.defense.tip}', 14),
                    label('兵力 ${t.hp} · 基础 12 秒 · 连破 ${t.streak}', 13, mint),
                  ],
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            for (final s in Stance.values)
              Expanded(
                child: button(
                  s.name,
                  () => act(() => t.stance = s),
                  active: t.stance == s,
                ),
              ),
          ],
        ),
        label(t.stance.tip, 14, amber),
        label('保留最近三条 · 退出或超时清空', 12),
        label(
          t.tactics.isEmpty ? '尚无军略' : t.tactics.map((c) => c.name).join(' → '),
          14,
          mint,
        ),
      ],
    );
    final cards = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        label('选一条军略，立即开战', 15, amber),
        for (final c in t.offers)
          SizedBox(
            height: 43,
            width: double.infinity,
            child: button(
              '${c.name}   ${c.tip}',
              () => act(() {
                t.pick(c);
                g.note =
                    '${t.stance.name}阵 · ${t.tactics.map((e) => e.name).join(" / ")}';
              }),
            ),
          ),
        FittedBox(child: label('每 4 秒可点破阵，追加伤害并穿透减伤', 12, mint)),
      ],
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/tower.png'),
              fit: BoxFit.cover,
              filterQuality: FilterQuality.none,
              opacity: .25,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loot != null && t.streak > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    jewel(loot, 26),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: label(
                          ' 奇珍 · ${loot.name} $rank★  ',
                          15,
                          gemColors[loot.index],
                        ),
                      ),
                    ),
                    button(
                      g.vault.active == loot.index ? '佩戴中' : '佩戴',
                      () => act(() => g.vault.equip(loot.index)),
                    ),
                  ],
                )
              else
                FittedBox(
                  child: label(
                    t.report.isEmpty
                        ? '奇阵试炼   ·   选阵布计   ·   精英必出奇珍'
                        : t.report,
                    15,
                    mint,
                  ),
                ),
              if (narrow) ...[
                formation,
                const Divider(),
                cards,
              ] else
                Row(
                  children: [
                    Expanded(child: formation),
                    const SizedBox(width: 20),
                    Expanded(child: cards),
                  ],
                ),
            ],
          ),
        ),
        if (g.build.fx && t.streak > 0 && loot != null)
          Positioned.fill(
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey(t.floor),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 950),
                builder: (_, v, _) =>
                    CustomPaint(painter: RelicBurst(v, loot, true)),
              ),
            ),
          ),
      ],
    );
  }
}
