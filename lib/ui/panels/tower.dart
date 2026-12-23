import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../../world/equipment.dart';
import '../../world/balance.dart';

class TowerPanel extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final VoidCallback close;
  const TowerPanel(this.g, this.act, this.close, {super.key});
  @override
  Widget build(BuildContext context) {
    final t = g.tower;
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/tower.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
              ),
              ColoredBox(color: ink.withAlpha(90)),
              Align(
                alignment: Alignment.topCenter,
                child: ColoredBox(
                  color: ink,
                  child: label(' 第 ${t.floor} 层  ·  ${t.guardian} ', 17, amber),
                ),
              ),
              Center(child: sprite('u${t.portrait}', 116)),
              Align(
                alignment: Alignment.bottomCenter,
                child: ColoredBox(
                  color: ink,
                  child: label(
                    ' 兵力 ${t.hp - t.damage} / ${t.hp}    限时 ${t.limit} 秒 ',
                    14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              label(
                '已通关 ${t.cleared} 层   ·   本层${t.elite ? "精英" : ""}兵力 +${towerBonus(t.floor)}%',
                17,
                amber,
              ),
              label(
                '攻击 +${t.attack}%    铜钱 +${t.coins}%    战法 +${t.burst}%',
                15,
                mint,
              ),
              label(
                '本层首通  ${t.reward}   ·   ${grades[t.minimum]}以上',
                14,
                rarityColors[t.minimum],
              ),
              label('奇阵试炼 · 兵力 ×1.88～2.5 · 掉落保底升一档 · 精英必出奇珍', 13),
              FittedBox(
                child: label(
                  t.report.isNotEmpty ? t.report : '连续爬塔可挂机，奇阵每层选阵与军略，切换将重打本层。',
                  13,
                  mint,
                ),
              ),
              Row(
                children: [
                  button(
                    t.active ? '退出爬塔' : '开始爬塔',
                    () => act(() {
                      g.toggleTower();
                      close();
                    }),
                    active: true,
                    icon: 'flag',
                  ),
                  const SizedBox(width: 6),
                  if (!t.active)
                    button(
                      '奇阵试炼',
                      () => act(() {
                        t.begin(g.random);
                        close();
                      }),
                      icon: 'crown',
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: label(
                        '最高连破 ${t.best} 层 · 秒伤需 ${(t.hp / t.limit).ceil()}',
                        13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
