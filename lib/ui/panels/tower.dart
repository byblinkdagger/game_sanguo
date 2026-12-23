import 'package:sanguo/world/balance.dart';
import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../../world/equipment.dart';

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
              Center(child: sprite('u${t.portrait}', 126)),
              Align(
                alignment: Alignment.bottomCenter,
                child: ColoredBox(
                  color: ink,
                  child: label(
                    ' 兵力 ${t.hp - t.damage} / ${t.hp}    限时 $bossSeconds 秒 ',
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
              label('已通关 ${t.cleared} 层   ·   全队永久加成', 17, amber),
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
              label('每层攻击 +2%，每 5 层铜钱 +10%，每 10 层战法 +25%。', 13),
              label('连续挑战，超时返回主线。退出保留本层剩余时间。', 13),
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
                  const SizedBox(width: 16),
                  label(
                    '建议秒伤 ${(t.hp / bossSeconds).ceil()}   ·   当前攻击 ${g.power}',
                    14,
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
