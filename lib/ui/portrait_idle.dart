import "challenge_page.dart";
import 'battle/auto_skill.dart';
import 'battle/relic_fx.dart';
import 'panels/draft.dart';
import 'panels/vault.dart';

import 'package:flutter/material.dart';
import '../domain/game.dart';
import '../world/campaign.dart';
import '../world/generals.dart';
import '../world/equipment.dart';
import 'battle/field.dart';
import 'battle/scenery.dart';
import 'shared/widgets.dart';

class PortraitIdle extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final VoidCallback rotate, dim, settings;
  const PortraitIdle(
    this.g,
    this.act, {
    required this.rotate,
    required this.dim,
    required this.settings,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final t = g.tower;
    final accent = Scenery.forGame(g).accent;
    final s = stages[g.stage];
    final name = t.active ? t.guardian : s.$3;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  sprite('crown', 24, amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: label(g.location, 19, amber),
                    ),
                  ),
                  button('好友挑战', () => openChallenge(context)),
                  const SizedBox(width: 4),
                  button('恢复横屏', rotate),
                  IconButton(
                    tooltip: '设置',
                    icon: const Icon(Icons.settings, color: amber),
                    onPressed: settings,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    color: panel,
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 14,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: label(
                                '$name${g.boss
                                    ? " · 剩余 ${t.limit - g.elapsed}s"
                                    : g.farm
                                    ? " · 驻守"
                                    : " · 第 ${g.wave + 1}/5 波"}',
                                14,
                                accent,
                              ),
                            ),
                            label('${g.hp - g.damage} / ${g.hp}', 13),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: 1 - g.damage / g.hp,
                          color: g.boss ? Colors.deepOrangeAccent : accent,
                          backgroundColor: ink,
                          minHeight: 6,
                        ),
                      ],
                    ),
                  ),
                  if (t.drafting)
                    TrialDraft(g, act, narrow: true)
                  else
                    AspectRatio(
                      aspectRatio: 2.42,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        alignment: const Alignment(-0.3, 0),
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox(
                          width: 800,
                          height: 258,
                          child: Battlefield(
                            g,
                            act,
                            clean: true,
                            portraitView: true,
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 34,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: label(g.note, 13, mint),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final stat in [
                              ('sword', g.power),
                              ('coins', g.gold),
                              ('shield', g.build.dust),
                            ])
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    children: [
                                      sprite(stat.$1, 21, amber),
                                      label(
                                        ' ${stat.$2}${stat.$1 == "shield" ? " 铁" : ""}',
                                        15,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            label('出战阵容', 15, amber),
                            const Spacer(),
                            label('点选下次专技  ·  ${g.charge}s', 13, mint),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (final i in g.team)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: InkWell(
                                    onTap: () => act(() => g.order(i)),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: g.next == i
                                            ? const Color(0xff493442)
                                            : panel,
                                        border: Border.all(
                                          color: g.next == i ? amber : panel,
                                        ),
                                      ),
                                      padding: const EdgeInsets.all(5),
                                      child: Column(
                                        children: [
                                          sprite('u${portrait(i)}', 51),
                                          label(heroes[i], 14),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: label(
                                              generals[i].skill,
                                              12,
                                              g.next == i
                                                  ? amber
                                                  : Colors.white70,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AutoSkill(g, act, wide: true),
                        if (!t.drafting && g.vault.active >= 0)
                          RelicButton(g.vault, act),
                        if (t.trial && !t.drafting) CounterButton(g, act),
                        Row(
                          children: [
                            Expanded(
                              child: button(
                                t.active ? '回主线' : '无尽塔',
                                () => act(g.toggleTower),
                                icon: 'flag',
                              ),
                            ),
                            if (!t.active) ...[
                              const SizedBox(width: 6),
                              Expanded(
                                child: button(
                                  g.farm ? '去推图' : '去刷兵',
                                  () => act(g.changeMode),
                                ),
                              ),
                            ],
                            const SizedBox(width: 6),
                            Expanded(child: button('暗屏', dim)),
                          ],
                        ),
                        if (!t.active)
                          button(
                            '奇阵试炼 · 军略三选一',
                            () => act(() => t.begin(g.random)),
                          ),
                        button(
                          '成就战报',
                          () => Navigator.pushNamed(context, '/honors'),
                          icon: 'trophy',
                        ),
                        ExpansionTile(
                          title: label(
                            '奇珍阁  ${g.vault.found}/4 ${g.vault.unread.isEmpty ? "" : "· 新"}',
                            15,
                            amber,
                          ),
                          children: [VaultPanel(g, act)],
                        ),
                        const Divider(),
                        label(
                          t.active
                              ? '本层首通 · ${grades[t.minimum]}以上'
                              : '${eras[eraFor(g.stage)]}  ·  ${s.$1} 年',
                          15,
                          accent,
                        ),
                        label(t.active ? t.reward : s.$4, 13),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            label('最近掉落', 15, amber),
                            const Spacer(),
                            label('累计击退 ${g.kills}', 13),
                          ],
                        ),
                        if (g.build.history.isEmpty)
                          label('战斗中获得的装备将显示在这里', 13, Colors.white60),
                        for (final entry in g.build.history.take(4))
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: label(entry, 13),
                          ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
