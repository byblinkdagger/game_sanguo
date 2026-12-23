import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../navigation.dart';
import '../../world/campaign.dart';
import '../../world/generals.dart';
import '../../world/balance.dart';

class Journal extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final Section page;
  const Journal(this.g, this.act, this.page, {super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(key: ValueKey(page), children: entries());
  List<Widget> entries() {
    switch (page) {
      case Section.story:
        return [
          for (final i in [
            for (int j = g.stage; j < stages.length; j++) j,
            for (int j = 0; j < g.stage; j++) j,
          ])
            line(
              sprite('flag', 30, i == g.stage ? amber : cream),
              '${i + 1} · ${stages[i].$2}   ${stages[i].$1} 年',
              stages[i].$4,
              [
                label(
                  i == g.stage
                      ? '征战中'
                      : i < g.stage
                      ? '已攻克'
                      : '待解锁',
                  14,
                  i == g.stage ? mint : cream,
                ),
              ],
            ),
        ];
      case Section.bonds:
        return [
          for (final b in bonds)
            line(
              sprite('shield', 32, amber),
              '${b.$1}  ·  战力 +${b.$3}% ',
              '${b.$2.map((i) => heroes[i]).join(' + ')}    ·    ${b.$4.name}',
              [label(b.$2.every(g.team.contains) ? '已激活' : '需同时出战', 14, mint)],
            ),
        ];
      case Section.mounts:
        return [
          for (int i = 0; i < mounts.length; i++)
            line(sprite('h$i', 48), mounts[i], '全队攻击 +${i * 15}', [
              if (i == g.mount + 1)
                button(
                  '驯服  ${g.horseCost} 铜',
                  g.gold >= g.horseCost ? () => act(g.ride) : null,
                )
              else
                label(
                  i == g.mount
                      ? '当前'
                      : i < g.mount
                      ? '已解锁'
                      : '待驯服',
                ),
            ]),
        ];
      default:
        return [
          line(
            sprite('trophy', 40, amber),
            '累计击退 ${g.kills} / ${g.goal} 人',
            '每击退 $missionKills 人奖励 $missionCoins 铜，领取全部累计奖励',
            [
              button(
                '领取 ${g.pending * missionCoins} 铜',
                g.kills >= g.goal ? () => act(g.claim) : null,
              ),
            ],
          ),
          line(
            sprite('crown', 40, amber),
            '天下归晋 · 已通关 ${g.round} 次',
            '通关后保留养成，进入更高难度的下一轮。',
          ),
          line(sprite('coins', 40, amber), '离线征战', '离线最多结算 8 小时，包含推图、装备与铜钱。'),
        ];
    }
  }
}
