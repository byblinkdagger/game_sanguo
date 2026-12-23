import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/campaign.dart';
import '../../world/camp.dart';
import '../../world/balance.dart';
import '../../world/generals.dart';
import '../shared/widgets.dart';

class Stable extends StatefulWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  const Stable(this.g, this.act, {super.key});
  @override
  State<Stable> createState() => _StableState();
}

class _StableState extends State<Stable> with SingleTickerProviderStateMixin {
  late int selected = widget.g.mount == 0 ? 1 : widget.g.mount;
  late final anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat();
  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.g, i = selected, rank = g.horseRanks[i];
    final owned = i <= g.ownedMount, ridden = i == g.mount;
    final skill = ridingSkills[i];
    final prior = i > g.ownedMount + 1;
    final wins = horseStages[i - 1];
    return Column(
      children: [
        Row(
          children: [
            for (int j = 1; j <= 4; j++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: button(
                    '${mounts[j]}${j == g.mount
                        ? " · 出战"
                        : j <= g.ownedMount
                        ? ""
                        : " · 未得"}',
                    () => setState(() => selected = j),
                    icon: 'h$j',
                    active: i == j,
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/field1.png',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.none,
                    ),
                    Align(
                      alignment: const Alignment(0, .4),
                      child: AnimatedBuilder(
                        animation: anim,
                        builder: (_, _) => Transform.scale(
                          scale: 2.45,
                          child: Image.asset(
                            'assets/ride${i}_${g.build.fx ? (anim.value * 4).floor() % 4 : 0}.png',
                            height: 114,
                            filterQuality: FilterQuality.none,
                            gaplessPlayback: true,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.topLeft,
                      child: ColoredBox(
                        color: ink,
                        child: label(
                          ' ${mounts[i]} · ${ridden
                              ? "出战"
                              : owned
                              ? "待命"
                              : "未驯服"} ',
                          15,
                          amber,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      children: [
                        label('骑术 · ${skill.$1}   ', 17, amber),
                        label('${"◆" * rank}${"◇" * (5 - rank)}', 16, mint),
                        const Spacer(),
                        label('草料 ${g.feed}', 14),
                      ],
                    ),
                    label(
                      '出战攻击 +${i * 15 + rank * 4}   ·   ${skill.$2} +${rank * ridingRates[i]}%',
                      15,
                    ),
                    label(
                      owned
                          ? rank == 5
                                ? '骑术已满阶'
                                : '下阶攻击 +4，${skill.$2} +${ridingRates[i]}% · 军令可得草料'
                          : prior
                          ? '先驯服${mounts[i - 1]} · 本马价格 ${horsePrices[i - 1]} 铜'
                          : wins > g.difficulty
                          ? '通关${stages[wins - 1].$2}后可驯服'
                          : '驯服后自动出战，可随时换乘',
                      13,
                      mint,
                    ),
                    Row(
                      children: [
                        if (!owned)
                          button(
                            '驯服  ${horsePrices[i - 1]} 铜',
                            !prior && g.canRide
                                ? () => widget.act(g.ride)
                                : null,
                            active: !prior && g.canRide,
                          )
                        else ...[
                          button(
                            ridden ? '下马' : '换乘',
                            () =>
                                widget.act(() => g.switchMount(ridden ? 0 : i)),
                          ),
                          const SizedBox(width: 6),
                          if (rank < 5)
                            button(
                              '驯养  ${g.feedCost(i)} 草料 · ${g.rideCost(i)} 铜',
                              g.canDrill(i)
                                  ? () => widget.act(() => g.drill(i))
                                  : null,
                              active: g.canDrill(i),
                            ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
