import 'dart:math';
import '../world/title.dart';
import '../world/generals.dart';
import 'game.dart';

/// SG1 freezes the roster and bond pool to the first 18 and 12 entries.
/// Keep the same draw order on all clients, independent of the campaign RNG.
class FriendChallenge {
  static const seconds = 30;
  final int seed;
  final List<int> pool;
  final int enemy, scene, health;
  const FriendChallenge._(
    this.seed,
    this.pool,
    this.enemy,
    this.scene,
    this.health,
  );

  factory FriendChallenge.generate() =>
      FriendChallenge(Random().nextInt(1000000));
  factory FriendChallenge(int seed) {
    RangeError.checkValueInInterval(seed, 0, 999999);
    var state = seed + 1;
    int draw(int n) {
      state = state * 48271 % 2147483647;
      return state % n;
    }

    final picks = [...bonds[draw(12)].$2];
    final rest = List.generate(18, (i) => i)..removeWhere(picks.contains);
    while (picks.length < 6) {
      picks.add(rest.removeAt(draw(rest.length)));
    }
    for (var i = 5; i > 0; i--) {
      final j = draw(i + 1);
      final tmp = picks[i];
      picks[i] = picks[j];
      picks[j] = tmp;
    }
    return FriendChallenge._(
      seed,
      List.unmodifiable(picks),
      rest[draw(rest.length)],
      [0, 8, 12][draw(3)],
      7900 + draw(6) * 100,
    );
  }

  String get code =>
      'SG1-${seed.toString().padLeft(6, "0")}-${(seed % 97).toString().padLeft(2, "0")}';
  static FriendChallenge? parse(String input) {
    final text = input.toUpperCase();
    if (RegExp(r'SG[0-9]+-').allMatches(text).length != 1) return null;
    final match = RegExp(
      r'(?<![A-Z0-9-])SG1-([0-9]{6})-[0-9]{2}(?![A-Z0-9-])',
    ).firstMatch(text);
    if (match == null) return null;
    final challenge = FriendChallenge(int.parse(match[1]!));
    return challenge.code == match[0] ? challenge : null;
  }

  String invitation([String? score]) => [
    '【$gameTitle · 好友挑战】$seconds 秒内击败${heroes[enemy]}！',
    if (score != null) score,
    '挑战码 $code',
    '复制整段，打开游戏 → 好友挑战 → 粘贴导入。六选三，看谁更快！',
  ].join('\n');
}

class ChallengeBattle extends Game {
  final FriendChallenge challenge;
  ChallengeBattle(this.challenge, List<int> picks) : super(challenge.seed) {
    if (picks.length != 3 ||
        picks.toSet().length != 3 ||
        !picks.every(challenge.pool.contains)) {
      throw ArgumentError('请从本场武将中选三人');
    }
    team = List.of(picks);
    for (final i in team) {
      levels[i] = 8;
    }
    stage = challenge.scene;
    mount = 2;
    build.auto = true;
  }

  @override
  bool get boss => true;
  @override
  int get hp => challenge.health;
  bool get finished => defeated || elapsed >= FriendChallenge.seconds;
  @override
  void tick() {
    if (!finished) super.tick();
  }

  // The challenge keeps the final hit visible and never awards campaign loot.
  @override
  void resolveStrike() {}

  String get share => challenge.invitation(
    finished
        ? '我用${team.map((i) => heroes[i]).join("、")}${defeated ? "，$elapsed 秒通关" : "，还差 ${hp - damage} 兵力"}，等你来战！'
        : null,
  );
}
