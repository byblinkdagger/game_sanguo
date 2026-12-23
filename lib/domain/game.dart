import 'state.dart';
import 'progression.dart';
import 'rewards.dart';
import 'combat.dart';

class Game extends GameState with Progression, Rewards, Combat {
  Game([super.seed]);
}
