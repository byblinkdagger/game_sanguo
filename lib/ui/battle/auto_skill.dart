import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../../world/generals.dart';
import '../shared/widgets.dart';

class AutoSkill extends StatelessWidget {
  final Game game;
  final ValueChanged<VoidCallback> act;
  final bool wide;
  const AutoSkill(this.game, this.act, {this.wide = false, super.key});
  @override
  Widget build(BuildContext context) {
    final auto = game.build.auto;
    final cd = game.build.cooldown;
    final next = game.nextBond?.$4 ?? Formation.fire;
    final accent = auto ? mint : amber;
    final detail = label(
      '${next.name}  ${cd == 0 ? "就绪" : "${cd}s"}',
      13,
      accent,
    );
    final toggle = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          auto ? Icons.pause_circle_filled : Icons.play_circle_fill,
          color: accent,
          size: 20,
        ),
        const SizedBox(width: 5),
        label(auto ? '自动战法 · 开' : '自动战法 · 关', 14, cream),
      ],
    );
    return Semantics(
      button: true,
      toggled: auto,
      child: Material(
        color: auto ? const Color(0xff194039) : ink,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: accent),
          borderRadius: BorderRadius.circular(5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => act(game.toggleAuto),
          child: Container(
            width: wide ? null : 144,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: wide
                ? SizedBox(
                    height: 32,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [toggle, const SizedBox(width: 22), detail],
                      ),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(child: toggle),
                      const SizedBox(height: 2),
                      FittedBox(child: detail),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
