import 'dart:math';
import '../world/equipment.dart';

class Builds {
  final quality = List.filled(16, 0);
  int dust = 0, dry = 0, scraps = 0;
  final history = <String>[];
  int attack(int i) => (items[i] * (100 + gradeBonus[quality[i]]) + 99) ~/ 100;
  int lines(int i) => 1 + quality[i] ~/ 2;
  int affix(int i, int line) => (traits[i] + line) % 4;
  int percent(int i, int line) => line == 0 ? roll(i) : quality[i] + 2 - line;
  String description(int i) => [
    for (int j = 0; j < lines(i); j++)
      '${affixes[affix(i, j)]} +${percent(i, j)}%',
  ].join('  ');
  bool canForge(int i) =>
      items[i] > 0 && quality[i] < 5 && dust >= forgeCosts[quality[i]];
  void forge(int i) {
    if (!canForge(i)) return;
    dust -= forgeCosts[quality[i]];
    quality[i]++;
  }

  // Weights per ten thousand drops. The 100th dry drop guarantees orange or better.
  int draw(Random rng, {int minimum = 0}) {
    final r = rng.nextInt(10000);
    final q = gradeThresholds.indexWhere((end) => r < end);
    final result = max(q, max(minimum, dry >= 99 ? 4 : 0));
    dry = result >= 4 ? 0 : dry + 1;
    return result;
  }

  final items = List.filled(16, 0),
      traits = List.filled(16, 0),
      worn = List.filled(4, -1);
  final learned = <int>{};
  bool auto = false, fx = true;
  int cooldown = 0;
  int count(int set) => worn.where((i) => i >= 0 && i ~/ 4 == set).length;
  int points(int kills) => min(5, 2 + kills ~/ 30) - learned.length;
  bool available(int i) =>
      !learned.contains(i) && (i % 3 == 0 || learned.contains(i - 1));
  void learn(int i, int kills) {
    if (available(i) && points(kills) > 0) learned.add(i);
  }

  void equip(int i) {
    if (items[i] > 0) worn[i % 4] = i;
  }

  void salvage(int n) {
    scraps += n;
    dust += scraps ~/ 15;
    scraps %= 15;
  }

  bool loot(int i, int value, Random rng, {int grade = 0}) {
    if (items[i] >= value && quality[i] >= grade) {
      salvage([1, 2, 4, 10, 30, 100][grade]);
      return false;
    }
    quality[i] = max(grade, quality[i]);
    if (items[i] == 0) traits[i] = rng.nextInt(4);
    items[i] = max(items[i], value);
    if (worn[i % 4] < 0) equip(i);
    return true;
  }

  int roll(int i) => min(10, 2 + items[i] ~/ 6) + quality[i];
  int stat(int type) {
    final n = count(type);
    final base = n >= 4
        ? [40, 30, 150, 60][type]
        : n >= 2
        ? [15, 12, 50, 20][type]
        : 0;
    int result = base;
    for (final i in worn) {
      if (i < 0) continue;
      for (int j = 0; j < lines(i); j++) {
        if (affix(i, j) == type) result += percent(i, j);
      }
    }
    return result;
  }

  int get crit => min(100, stat(1) + (learned.contains(3) ? 15 : 0));
  int get coins =>
      stat(3) + (learned.contains(6) ? 25 : 0) + (learned.contains(8) ? 80 : 0);
  int get burst => 300 + stat(2) + (learned.contains(5) ? 300 : 0);
}
