import 'dart:math';
import '../world/treasures.dart';
import '../world/balance.dart';
import '../world/campaign.dart';

class Tower {
  bool trial = false, drafting = false;
  Stance stance = Stance.spear;
  final tactics = <Tactic>[];
  final offers = <Tactic>[];
  int streak = 0, best = 0;
  String report = '';
  bool counter = false, broke = false;
  bool get opening => trial && !drafting && !counter && elapsed % 4 == 3;
  void intercept() {
    if (opening) counter = true;
  }

  Defense get defense => Defense.values[cleared % Defense.values.length];
  int get limit => bossSeconds - count(Tactic.gamble) * 2;
  int count(Tactic card) => tactics.where((c) => c == card).length;
  int get critical =>
      trial ? (stance == Stance.wings ? 22 : 0) + 20 * count(Tactic.focus) : 0;
  int get progress => trial ? 2 + 3 * count(Tactic.spoils) : 1;

  void draft(Random rng) {
    drafting = true;
    final deck = Tactic.values.toList()..shuffle(rng);
    offers
      ..clear()
      ..addAll(deck.take(3));
  }

  void begin(Random rng) {
    if (active) return;
    reset(running: true);
    trial = true;
    report = '';
    draft(rng);
  }

  void pick(Tactic card) {
    if (!drafting || !offers.contains(card)) return;
    if (tactics.length == 3) tactics.removeAt(0);
    tactics.add(card);
    drafting = false;
    offers.clear();
  }

  void leave() {
    if (trial) reset(running: false);
    active = false;
    trial = drafting = false;
    tactics.clear();
    offers.clear();
    streak = 0;
  }

  int modify(int hit, {required bool crit, required bool hero}) {
    if (!trial) return hit;
    final boost = switch (stance) {
      Stance.spear => elapsed <= 4 ? 65 : 0,
      Stance.wings => 0,
      Stance.line => elapsed * 5,
    };
    final power =
        100 +
        boost +
        25 * count(Tactic.siege) +
        65 * count(Tactic.gamble) -
        10 * count(Tactic.spoils) +
        (hero ? 70 * count(Tactic.echo) : 0) +
        (elapsed <= 3 ? 90 * count(Tactic.ambush) : 0) +
        (elapsed >= 7 ? 80 * count(Tactic.rally) : 0);
    final guard = switch (defense) {
      Defense.wall => elapsed <= 4 ? 55 : 0,
      Defense.rage => elapsed >= 7 ? 50 : 0,
      Defense.veil => crit ? 0 : 30,
    };
    broke = counter;
    counter = false;
    return broke
        ? hit * (power + 100) ~/ 100
        : hit * power * (100 - guard) ~/ 10000;
  }

  int cleared = 0, damage = 0, elapsed = 0;
  bool active = false;
  int get floor => cleared + 1;
  bool get elite => floor % 5 == 0;
  int get hp => trial ? baseHp * (185 + min(65, floor * 3)) ~/ 100 : baseHp;
  int get baseHp =>
      (120 + 45 * floor + 9 * floor * floor) *
      (elite ? 3 : 2) *
      (100 + towerBonus(floor)) ~/
      200;
  int get attack => cleared * 2;
  int get coins => cleared ~/ 5 * 10;
  int get burst => cleared ~/ 10 * 25;
  int get minimum => baseGrade + (trial ? 1 : 0);
  int get baseGrade => floor % 10 == 0
      ? 4
      : elite
      ? 3
      : 2;
  String get guardian => guardians[cleared % 5];
  int get portrait => guardianSprites[cleared % 5];
  String get reward =>
      '攻击 +2%${elite ? " · 铜钱 +10%" : ""}${floor % 10 == 0 ? " · 战法 +25%" : ""}';
  void reset({required bool running}) {
    damage = elapsed = 0;
    counter = broke = false;
    active = running;
  }
}
