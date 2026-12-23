import '../../world/camp.dart';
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
    final next = talentThresholds.where((n) => n > g.kills).firstOrNull;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: label(
                  '余 ${b.points(g.kills)} 点  ·  ${next == null ? '点数已满' : '再杀 ${next - g.kills} 人 +1'}',
                  14,
                  mint,
                ),
              ),
            ),
            for (int slot = 0; slot < 2; slot++) ...[
              button(
                '存${slot + 1}',
                b.learned.isEmpty ? null : () => act(() => b.savePlan(slot)),
              ),
              button(
                '用${slot + 1} · ${b.plans[slot].length}点',
                b.plans[slot].isEmpty
                    ? null
                    : () => act(() => b.usePlan(slot, g.kills)),
                active:
                    b.plans[slot].isNotEmpty &&
                    b.plans[slot].length == b.learned.length &&
                    b.learned.containsAll(b.plans[slot]),
              ),
              const SizedBox(width: 8),
            ],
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
                for (int k = 0; k < 4; k++) ...[
                  if (k != 0) const Icon(Icons.arrow_right, color: amber),
                  Expanded(child: node(k == 3 ? 9 + row : row * 3 + k)),
                ],
              ],
            ),
          ),
        label(
          '点击末级退点 · 三路绝学限选一门    |    暴击 ${g.crit}%   战法 ${g.burst}%   铜钱 +${g.coins}%',
          12,
          mint,
        ),
      ],
    );
  }

  Widget node(int i) {
    final b = g.build;
    final info = i >= 9 ? mastery[i - 9] : talents[i];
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
        onPressed: b.refundable(i)
            ? () => act(() => b.refund(i))
            : ready
            ? () => act(() => b.learn(i, g.kills))
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              lit
                  ? (b.refundable(i)
                        ? Icons.remove_circle_outline
                        : Icons.check_circle)
                  : ready
                  ? (i >= 9 ? Icons.stars : Icons.add_circle_outline)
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
                  '${info.$1}  ${info.$2}',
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
