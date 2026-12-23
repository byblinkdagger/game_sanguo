import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../domain/honors.dart';
import '../../world/camp.dart';
import '../../world/balance.dart';
import '../shared/widgets.dart';

class Orders extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  const Orders(this.g, this.act, {super.key});
  @override
  Widget build(BuildContext context) {
    final n = g.pending;
    return Column(
      children: [
        Row(
          children: [
            sprite('flag', 26, amber),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label(
                    '巡营 · 每 $missionKills 杀  +$missionCoins 铜  +1 草料',
                    14,
                    amber,
                  ),
                  label(
                    '累计 ${g.kills} 杀 · 下次还差 ${missionKills - (g.kills - g.legacyKills) % missionKills} 杀',
                    12,
                  ),
                ],
              ),
            ),
            button('领取 $n 份', n > 0 ? () => act(g.claim) : null, active: n > 0),
            const SizedBox(width: 12),
            label('成就 ${g.earnedCount}/${g.honors.length}  ', 13, mint),
            button(
              '成就战报',
              () => Navigator.pushNamed(context, '/honors'),
              icon: 'trophy',
            ),
          ],
        ),
        for (int row = 0; row < 2; row++)
          Expanded(
            child: Row(
              children: [
                for (final type in OrderType.values.skip(row * 2).take(2))
                  Expanded(child: card(type)),
              ],
            ),
          ),
        label(
          '各线独立结算 · 离线进度保留 · 领取后开启下一阶    |    草料 ${g.feed}   精铁 ${g.build.dust}',
          12,
          mint,
        ),
      ],
    );
  }

  Widget card(OrderType type) {
    final o = g.orderFor(type);
    return Container(
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: panel,
        border: Border.all(color: o.ready ? amber : const Color(0xff514661)),
      ),
      child: Row(
        children: [
          sprite(type.icon, 25, o.ready ? amber : cream),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: label(
                    '${type.name} ${o.complete ? "全通" : o.tier + 1}  ·  ${type.goal} ${o.progress}/${o.target}',
                    14,
                    amber,
                  ),
                ),
                const SizedBox(height: 2),
                LinearProgressIndicator(
                  value: (o.progress / o.target).clamp(0, 1),
                  backgroundColor: ink,
                  color: mint,
                  minHeight: 4,
                ),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: label(
                    o.complete
                        ? '全部奖励已领'
                        : '+${o.copper} 铜  ·  +${o.iron} 铁  ·  +${o.feed} 草料',
                    12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          button(
            o.complete
                ? '完成'
                : o.ready
                ? '领奖'
                : '进行中',
            o.ready ? () => act(() => g.collectOrder(type)) : null,
            active: o.ready,
          ),
        ],
      ),
    );
  }
}
