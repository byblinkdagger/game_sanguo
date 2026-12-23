import 'state.dart';
import 'progression.dart';
import 'rewards.dart';
import 'combat.dart';
import 'camp.dart';

class Game extends GameState with Progression, Rewards, Combat, Camp {
  Game([super.seed]);
}
