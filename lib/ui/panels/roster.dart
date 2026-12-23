import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../../world/generals.dart';
import '../../world/campaign.dart';

class Roster extends StatefulWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;

  const Roster(this.g, this.act, {super.key});
  @override
  State<Roster> createState() => _RosterState();
}

class _RosterState extends State<Roster> {
  Game get g => widget.g;
  ValueChanged<VoidCallback> get act => widget.act;
  int focus = 0;
  @override
  Widget build(BuildContext context) {
    final i = focus;
    final spec = generals[i];
    final r = g.ranks[i];
    return Row(
      children: [
        SizedBox(
          width: 325,
          child: ListView(
            key: const PageStorageKey('roster'),
            children: [
              for (int j = 0; j < heroes.length; j++)
                Container(
                  color: j == i ? const Color(0xff544258) : panel,
                  margin: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => setState(() => focus = j),
                          child: Row(
                            children: [
                              sprite('u${portrait(j)}', 45),
                              const SizedBox(width: 6),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      label(
                                        '${heroes[j]} ${g.team.first == j
                                            ? "· 主将"
                                            : g.has(j)
                                            ? "· 在阵"
                                            : ""}',
                                        14,
                                        g.has(j) ? mint : cream,
                                      ),
                                      label(
                                        g.difficulty < g.requiredWins(j)
                                            ? '通关 · ${stages[g.requiredWins(j) - 1].$2}'
                                            : '${generals[j].skill}  Lv.${g.levels[j]}',
                                        12,
                                        amber,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      button(
                        '${g.levels[j] == 0 ? "招募" : "升级"}  ${g.cost(j)} 铜',
                        g.canTrain(j)
                            ? () => act(() {
                                g.train(j);
                                focus = j;
                              })
                            : null,
                        active: j == i,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                children: [
                  label(
                    '${heroes[i]}  ·  ${g.levels[i] > 0
                        ? "攻击 ${g.attack(i)}"
                        : g.difficulty < g.requiredWins(i)
                        ? "通关${stages[g.requiredWins(i) - 1].$2}可招募"
                        : "未招募"}',
                    16,
                    cream,
                  ),
                  const Spacer(),
                  if (g.has(i) && g.team.first != i)
                    button('任主将', () => act(() => g.lead(i))),
                  if (g.levels[i] > 0)
                    button(
                      g.has(i) ? '离队' : '出战',
                      (g.has(i) ? g.team.length > 1 : g.team.length < 3)
                          ? () => act(() => g.toggle(i))
                          : null,
                    ),
                ],
              ),
              label('${spec.skill}  ·  ${spec.effect}', 14, amber),
              label(spec.passive, 14, mint),
              Row(
                children: [
                  sprite('arm$i', 32),
                  const SizedBox(width: 6),
                  Expanded(
                    child: label('${spec.arm}  +$r   ·   ${spec.mastery}', 14),
                  ),
                ],
              ),
              Row(
                children: [
                  label('玄铁 ${g.build.dust}   ', 14, mint),
                  if (r < 3)
                    button(
                      '锻造  ${smithCoins[r]} 铜  ${smithIron[r]} 铁',
                      g.canSmith(i) ? () => act(() => g.smith(i)) : null,
                    )
                  else
                    label('专武已满阶', 14, amber),
                ],
              ),
              label('每阶另加 6 攻击。战场点头像指定下次专技，主将骑乘。', 12),
            ],
          ),
        ),
      ],
    );
  }
}
