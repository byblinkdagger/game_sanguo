import 'package:flutter/widgets.dart';
import '../../domain/game.dart';

class BattleAudio extends InheritedWidget {
  final ValueChanged<String> play;
  const BattleAudio({required this.play, required super.child, super.key});

  static void emit(BuildContext context, String name) {
    context.getInheritedWidgetOfExactType<BattleAudio>()?.play(name);
  }

  static String? cue(Game g, int previous) {
    if (g.sequence != previous + 1 || g.silentSequence == g.sequence) {
      return null;
    }
    if (g.vault.glow == 3) return 'loot';
    if (g.critical || g.lastCounter) return 'critical';
    if (g.special || g.artist >= 0 || g.vault.proc != null) return 'skill';
    return g.sequence.isOdd ? 'hit' : null;
  }

  @override
  bool updateShouldNotify(BattleAudio oldWidget) => false;
}
