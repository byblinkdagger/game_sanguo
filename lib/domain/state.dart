import '../world/balance.dart';
import '../world/camp.dart';
import 'dart:math';
import '../world/campaign.dart';
import '../world/generals.dart';
import 'builds.dart';
import 'tower.dart';
import 'vault.dart';

abstract class GameState {
  final ranks = List.filled(heroes.length, 0);
  int artist = -1,
      turn = 0,
      charge = 4,
      shout = 0,
      charm = 0,
      expeditions = 0,
      coinFraction = 0;
  int get next => team[turn % team.length];
  bool has(int i) => team.contains(i);
  Iterable<Bond> get activeBonds => bonds.where((b) => b.$2.every(has));
  int get links => activeBonds.length;
  int bondTurn = 0;
  Bond? lastBond;
  Bond? get nextBond {
    final active = activeBonds.toList();
    return active.isEmpty ? null : active[bondTurn % active.length];
  }

  int get enemyBonus =>
      tower.active ? towerBonus(tower.floor) : campaignBonus(difficulty, boss);

  int get crit => min(
    100,
    build.crit +
        riding(3) +
        tower.critical +
        (has(1) && boss ? 12 : 0) +
        (has(3) ? 3 * mount : 0) +
        (has(10) ? 6 * links : 0) +
        (has(12) ? 10 : 0) +
        (charm > 0 && has(10) ? 30 + 10 * ranks[10] : 0),
  );
  int get extraAttack =>
      (has(0) ? 5 * (team.length - 1) : 0) +
      (has(5) && elapsed >= 4 ? 18 : 0) +
      (has(6) && damage == 0 ? 18 : 0) +
      (has(11) && boss && elapsed <= 3 ? 25 : 0) +
      (has(13)
          ? 4 *
                build.worn
                    .where((v) => v >= 0)
                    .map((v) => v ~/ 4)
                    .toSet()
                    .length
          : 0) +
      (has(16) ? 5 * mount : 0) +
      (has(17) && tower.active ? 20 : 0) +
      (shout > 0 && has(2) ? 25 + 10 * ranks[2] : 0);
  int get normal =>
      (build.learned.contains(2) ? 160 : 100) +
      (has(2) ? 20 : 0) +
      (has(14) && build.cooldown > 0 ? 35 : 0);
  final Random random;
  GameState([int? seed]) : random = Random(seed);
  int gold = 300,
      stage = 0,
      wave = 0,
      campaignDamage = 0,
      campaignElapsed = 0,
      mount = 0,
      kills = 0,
      claims = 0,
      round = 0;
  bool sound = false;
  int stable = 0, feed = 0;
  final horseRanks = List.filled(mounts.length, 0);
  final orderTiers = List.filled(OrderType.values.length, 0);
  int get ownedMount => max(stable, mount);
  int riding(int i) => mount == i ? horseRanks[i] * ridingRates[i] : 0;
  final build = Builds();
  final tower = Tower();
  final vault = Vault();
  int get damage => tower.active ? tower.damage : campaignDamage;
  set damage(int n) {
    if (tower.active) {
      tower.damage = n;
    } else {
      campaignDamage = n;
    }
  }

  int get elapsed => tower.active ? tower.elapsed : campaignElapsed;
  set elapsed(int n) {
    if (tower.active) {
      tower.elapsed = n;
    } else {
      campaignElapsed = n;
    }
  }

  int get burst =>
      build.burst +
      riding(2) +
      tower.burst +
      (has(7) ? 55 : 0) +
      (has(8) ? 25 * build.learned.where((i) => i >= 3 && i <= 5).length : 0);
  int get coins => build.coins + riding(1) + tower.coins + (has(4) ? 20 : 0);
  String get location =>
      tower.active ? '无尽塔 · 第 ${tower.floor} 层' : stages[stage].$2;
  List<int> levels = List.filled(heroes.length, 0)..first = 1, team = [0];
  List<int> get gear => [
    for (final i in build.worn) i < 0 ? 0 : build.attack(i),
  ];
  int hit = 0, sequence = 0, silentSequence = -1;
  int critPercent = 100, bestCrit = 0, counterKills = 0;
  bool lastCounter = false;
  bool special = false, critical = false, defeated = false;
  bool farm = false;
  String note = '主公，招募关羽、张飞可激活桃园结义';
  int get bonus => activeBonds.fold(0, (n, b) => n + b.$3);
  int attack(int i) => 8 + i + levels[i] * 4 + ranks[i] * 6;
  int get power =>
      ((team.fold<int>(0, (a, i) => a + attack(i)) +
          gear.reduce((a, b) => a + b) +
          mount * 15 +
          horseRanks[mount] * 4) *
      (100 +
          bonus +
          extraAttack +
          tower.attack +
          (boss ? riding(4) : 0) +
          build.stat(0) +
          (build.learned.contains(0) ? 15 : 0) +
          (boss && build.learned.contains(1) ? 35 : 0)) ~/
      100);
  bool get boss => tower.active || (wave == 4 && !farm);
  int get difficulty => round * stages.length + stage;
  int get hp => tower.active
      ? tower.hp
      : (45 + 25 * difficulty + 6 * difficulty * difficulty) *
            (boss ? 4 : 1) *
            (100 + enemyBonus) ~/
            100;
  int legacyKills = 0;
  int bestDrop = -1;
  String summary = '';
}
