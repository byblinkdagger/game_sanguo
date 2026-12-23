import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../navigation.dart';
import '../../world/campaign.dart';
import '../../world/generals.dart';

class Journal extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final Section page;
  const Journal(this.g, this.act, this.page, {super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(key: ValueKey(page), children: entries(context));
  List<Widget> entries(BuildContext context) {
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
      default:
        return [];
    }
  }
}
