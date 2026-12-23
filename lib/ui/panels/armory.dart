import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import 'dart:math';
import '../../world/equipment.dart';

class Armory extends StatefulWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;

  const Armory(this.g, this.act, {super.key});
  @override
  State<Armory> createState() => _ArmoryState();
}

class _ArmoryState extends State<Armory> {
  Game get g => widget.g;
  ValueChanged<VoidCallback> get act => widget.act;
  int slot = 0, selected = 0;
  bool showHistory = false;
  @override
  Widget build(BuildContext context) {
    final b = g.build;
    return Column(
      children: [
        Row(
          children: [
            for (int i = 0; i < 4; i++)
              Expanded(
                child: button(
                  '${slots[i]} +${g.gear[i]}',
                  () => setState(() {
                    slot = i;
                    selected = max(0, b.worn[i] ~/ 4);
                    showHistory = false;
                  }),
                  active: !showHistory && slot == i,
                ),
              ),
            button(
              '掉落记录',
              () => setState(() => showHistory = true),
              active: showHistory,
            ),
          ],
        ),
        Expanded(
          child: showHistory
              ? ListView(
                  children: [
                    label(
                      '玄铁 ${b.dust}  ·  铁屑 ${b.scraps}/15   ·   最多再掉 ${100 - b.dry} 件必出传说或神话',
                      16,
                      amber,
                    ),
                    label('凡品 → 良品 → 精良 → 史诗 → 传说 → 神话。精良解锁第二词条，传说解锁第三词条。', 14),
                    label(
                      '同名取最高基础攻击与品质。重复分解得铁屑，15 屑合 1 铁。记录最近 20 次提升或史诗以上掉落。',
                      13,
                      mint,
                    ),
                    if (g.summary.isNotEmpty) label(g.summary, 14, amber),
                    for (final entry in b.history)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: label(entry, 14),
                      ),
                  ],
                )
              : Row(
                  children: [
                    SizedBox(
                      width: 265,
                      child: Column(
                        children: [
                          for (int j = 0; j < 4; j++)
                            Expanded(child: choice(j * 4 + slot)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: detail(selected * 4 + slot)),
                  ],
                ),
        ),
      ],
    );
  }

  Widget choice(int i) {
    final b = g.build;
    final j = i ~/ 4;
    final has = b.items[i] > 0;
    final color = has ? rarityColors[b.quality[i]] : Colors.white38;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      color: selected == j ? const Color(0xff504061) : panel,
      child: TextButton(
        onPressed: () => setState(() => selected = j),
        child: Row(
          children: [
            sprite(['sword', 'shield', 'flag', 'crown'][slot], 24, color),
            const SizedBox(width: 8),
            label(
              '${sets[j]}${slots[slot]}   ${has ? grades[b.quality[i]] : "未获得"}',
              14,
              color,
            ),
            const Spacer(),
            if (has) label('+${b.attack(i)}', 14, color),
            if (b.worn[slot] == i)
              const Icon(Icons.check, size: 18, color: mint),
          ],
        ),
      ),
    );
  }

  Widget detail(int i) {
    final b = g.build;
    final j = i ~/ 4;
    final has = b.items[i] > 0;
    final q = b.quality[i];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Row(
          children: [
            label('${sets[j]}套装  ${b.count(j)}/4', 17, amber),
            const Spacer(),
            label('玄铁 ${b.dust}', 15, mint),
          ],
        ),
        label('2 / 4 件加成   ${effects[j]}', 14),
        if (has) ...[
          label(
            '基础攻击 ${b.items[i]}   ·   ${grades[q]} +${gradeBonus[q]}%   ·   实际 +${b.attack(i)}',
            15,
            rarityColors[q],
          ),
          label(b.description(i), 14),
          Row(
            children: [
              button(
                b.worn[slot] == i ? '已装备' : '装备',
                b.worn[slot] == i ? null : () => act(() => b.equip(i)),
                active: true,
              ),
              const SizedBox(width: 6),
              button(
                '洗练 60 铜',
                g.gold >= 60 ? () => act(() => g.reforge(i)) : null,
              ),
              const SizedBox(width: 6),
              if (q < 5)
                button(
                  '升${grades[q + 1]} · ${forgeCosts[q]} 铁',
                  b.canForge(i) ? () => act(() => b.forge(i)) : null,
                )
              else
                label('最高品质', 14, rarityColors[q]),
            ],
          ),
        ] else ...[
          label('尚未获得 · 击败敌军或挑战无尽塔获取', 14, mint),
          label('首领必掉装备，塔内每 10 层保底传说。', 14),
        ],
      ],
    );
  }
}
