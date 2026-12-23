import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';
import '../../world/equipment.dart';

class Talents extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;

  const Talents(this.g, this.act, {super.key});
  @override
  Widget build(BuildContext context) {
    final b = g.build;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: label(
                  '余 ${b.points(g.kills)} 点  ·  每 30 杀 +1，最多 5 点',
                  14,
                  mint,
                ),
              ),
            ),
            label('暴击 ${g.crit}%   战法 ${g.burst}%   铜钱 +${g.coins}%  ', 13),
            button(
              '免费重置',
              b.learned.isEmpty ? null : () => act(b.learned.clear),
            ),
          ],
        ),
        for (int row = 0; row < 3; row++)
          Expanded(
            child: Row(
              children: [
                label(['猛攻', '谋略', '后勤'][row], 15, amber),
                const SizedBox(width: 12),
                for (int k = 0; k < 3; k++) ...[
                  if (k != 0) const Icon(Icons.arrow_right, color: amber),
                  Expanded(child: node(row * 3 + k)),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget node(int i) {
    final b = g.build;
    final lit = b.learned.contains(i);
    final ready = b.available(i) && b.points(g.kills) > 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 230),
      decoration: BoxDecoration(
        color: lit ? const Color(0xff205449) : panel,
        border: Border.all(
          color: lit
              ? mint
              : ready
              ? amber
              : Colors.white12,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
      child: TextButton(
        onPressed: ready ? () => act(() => b.learn(i, g.kills)) : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              lit
                  ? Icons.check_circle
                  : ready
                  ? Icons.add_circle_outline
                  : Icons.lock_outline,
              color: lit
                  ? mint
                  : ready
                  ? amber
                  : Colors.white38,
              size: 17,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: label(
                  '${talents[i].$1}  ${talents[i].$2}',
                  13,
                  lit
                      ? mint
                      : ready
                      ? amber
                      : Colors.white60,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
