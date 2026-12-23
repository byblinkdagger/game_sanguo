import 'panels/stable.dart';
import 'panels/orders.dart';
import 'panels/draft.dart';
import 'panels/vault.dart';
import 'challenge_page.dart';
import 'package:flutter/material.dart';
import '../domain/game.dart';
import '../world/campaign.dart';
import 'navigation.dart';
import 'shared/widgets.dart';
import 'battle/field.dart';
import 'panels/roster.dart';
import 'panels/armory.dart';
import 'panels/talents.dart';
import 'panels/tower.dart';
import 'panels/journal.dart';

class Landscape extends StatefulWidget {
  final Game game;
  final ValueChanged<VoidCallback> act;
  final VoidCallback settings;
  const Landscape(this.game, this.act, this.settings, {super.key});
  @override
  State<Landscape> createState() => _LandscapeState();
}

class _LandscapeState extends State<Landscape> {
  Section? page;
  void close() => setState(() => page = null);
  Game get g => widget.game;
  ValueChanged<VoidCallback> get act => widget.act;
  Widget content(Section section) => switch (section) {
    Section.vault => VaultPanel(g, act),
    Section.team => Roster(g, act),
    Section.tower => TowerPanel(g, act, close),
    Section.gear => Armory(g, act),
    Section.talents => Talents(g, act),
    Section.mounts => Stable(g, act),
    Section.missions => Orders(g, act),
    _ => Journal(g, act, section),
  };
  @override
  Widget build(BuildContext context) {
    final era = eraFor(g.stage);
    return Center(
      child: FittedBox(
        child: SizedBox(
          width: 800,
          height: 360,
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    sprite('crown', 24, amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: label(
                          g.tower.active
                              ? g.location
                              : '${eras[era]}  ${g.round + 1}-${g.stage + 1}  ${g.location}',
                          18,
                          amber,
                        ),
                      ),
                    ),
                    sprite('sword', 22, mint),
                    label(' ${g.power}   ', 16, mint),
                    sprite('coins', 22, amber),
                    label(' ${g.gold}   ', 16, amber),
                    button(
                      g.tower.active
                          ? '回主线'
                          : g.farm
                          ? '去推图'
                          : '去刷兵',
                      () => act(g.tower.active ? g.toggleTower : g.changeMode),
                    ),
                    const SizedBox(width: 6),
                    button(
                      '无尽塔',
                      () => setState(() => page = Section.tower),
                      active: page == Section.tower || g.tower.active,
                      icon: 'flag',
                    ),
                    const SizedBox(width: 6),
                    button("好友挑战", () => openChallenge(context)),
                    IconButton(
                      tooltip: '设置',
                      onPressed: widget.settings,
                      icon: const Icon(Icons.settings, color: amber),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: page == null
                    ? g.tower.drafting
                          ? TrialDraft(g, act)
                          : Battlefield(g, act)
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                label(page!.title, 19, amber),
                                const Spacer(),
                                button('返回战场 ×', close),
                              ],
                            ),
                            Expanded(child: content(page!)),
                          ],
                        ),
                      ),
              ),
              SizedBox(
                height: 54,
                child: Row(
                  children: [
                    for (final item in Section.tabs)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: button(
                            item.title +
                                ((item == Section.missions &&
                                            (g.pending > 0 ||
                                                g.readyOrders > 0)) ||
                                        (item == Section.vault &&
                                            g.vault.unread.isNotEmpty)
                                    ? ' !'
                                    : ''),
                            () => setState(
                              () => page = item == page ? null : item,
                            ),
                            icon: item.icon,
                            active: page == item,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
