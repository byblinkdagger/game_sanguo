import 'auto_skill.dart';
import 'package:sanguo/world/balance.dart';
import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/campaign.dart';
import '../../world/equipment.dart';
import '../../world/generals.dart';
import '../shared/widgets.dart';
import 'scenery.dart';
import 'units.dart';

class Battlefield extends StatefulWidget {
  final Game game;
  final ValueChanged<VoidCallback> act;
  final bool clean, portraitView;
  final int? enemyPortrait;
  const Battlefield(
    this.game,
    this.act, {
    this.clean = false,
    this.enemyPortrait,
    this.portraitView = false,
    super.key,
  });
  @override
  State<Battlefield> createState() => _BattlefieldState();
}

class _BattlefieldState extends State<Battlefield>
    with TickerProviderStateMixin {
  late final anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  late final weather = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  late int sequence;
  @override
  void initState() {
    super.initState();
    sequence = widget.game.sequence;
    anim.forward();
    if (widget.game.build.fx) weather.repeat();
  }

  @override
  void didUpdateWidget(Battlefield old) {
    super.didUpdateWidget(old);
    if (sequence != widget.game.sequence) {
      sequence = widget.game.sequence;
      anim.forward(from: 0);
    }
    if (weather.isAnimating != widget.game.build.fx) {
      if (widget.game.build.fx) {
        weather.repeat();
      } else {
        weather.stop();
      }
    }
  }

  @override
  void dispose() {
    weather.dispose();
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final act = widget.act;
    final pip = widget.clean;
    final scene = Scenery.forGame(g);
    final tower = g.tower.active;

    final s = stages[g.stage];
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/${scene.asset}.png',
            fit: BoxFit.fill,
            filterQuality: FilterQuality.none,
          ),
        ),
        if (g.build.fx)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: Atmosphere(
                    scene.weather,
                    weather,
                    tower && g.tower.elite,
                  ),
                ),
              ),
            ),
          ),
        AnimatedBuilder(
          animation: anim,
          builder: (context, child) =>
              Units(g, anim.value, enemyPortrait: widget.enemyPortrait),
        ),
        if (!pip)
          Positioned(
            top: 4,
            left: 8,
            child: ColoredBox(
              color: ink.withAlpha(208),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final i in g.team)
                        InkWell(
                          onTap: () => act(() => g.order(i)),
                          child: Container(
                            width: 54,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: g.next == i ? amber : panel,
                                width: 2,
                              ),
                            ),
                            child: sprite('u${portrait(i)}', 40),
                          ),
                        ),
                    ],
                  ),
                  label('${generals[g.next].skill}  ${g.charge}s', 13, amber),
                ],
              ),
            ),
          ),
        if (!pip) Positioned(right: 12, bottom: 32, child: AutoSkill(g, act)),
        if (!widget.clean)
          Positioned(
            top: 6,
            right: 10,
            child: Container(
              color: ink.withAlpha(212),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  label(
                    tower
                        ? (g.tower.elite ? '精英守关' : '登楼试炼')
                        : g.farm
                        ? '驻守刷兵'
                        : '${s.$1} 年 · ${eras[eraFor(g.stage)]}',
                    14,
                    scene.accent,
                  ),
                  if (g.enemyBonus > 0)
                    label('兵力 +${g.enemyBonus}%', 12, cream),
                  if (tower)
                    label('首通 · ${grades[g.tower.minimum]}以上', 12)
                  else if (!g.farm)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int j = 0; j < 5; j++)
                          Container(
                            width: j == 4 ? 22 : 15,
                            height: 5,
                            margin: const EdgeInsets.fromLTRB(2, 5, 0, 1),
                            color: j <= g.wave
                                ? (j == 4
                                      ? Colors.deepOrangeAccent
                                      : scene.accent)
                                : Colors.white30,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        if (!widget.portraitView)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 340,
              color: ink.withAlpha(225),
              padding: const EdgeInsets.all(7),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  label(
                    '${tower ? g.tower.guardian : s.$3}${g.boss ? "首领  ·  剩余 ${bossSeconds - g.elapsed} 秒" : "  ·  第 ${g.wave + 1}/5 波"}    ${g.hp - g.damage} / ${g.hp}',
                    14,
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: 1 - g.damage / g.hp,
                    color: const Color(0xffff6954),
                    backgroundColor: panel,
                    minHeight: 6,
                  ),
                ],
              ),
            ),
          ),
        if (!widget.portraitView)
          Positioned(
            bottom: 4,
            left: 0,
            right: 0,
            child: Center(
              child: ColoredBox(
                color: ink,
                child: label('  ${g.note}  ', 14, mint),
              ),
            ),
          ),
      ],
    );
  }
}
