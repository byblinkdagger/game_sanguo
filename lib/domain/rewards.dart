import 'dart:math';
import '../world/balance.dart';
import '../world/equipment.dart';
import '../world/campaign.dart';
import 'state.dart';

mixin Rewards on GameState {
  void finishEnemy() {
    kills++;
    // Preserve partial copper across kills and saves.
    final cents = killCents(
      stage: stage,
      floor: tower.active ? tower.floor : null,
      boss: boss,
      farm: farm,
    );
    coinFraction += cents * (100 + coins);
    final reward = coinFraction ~/ 10000;
    coinFraction %= 10000;
    gold += reward;
    if (boss) {
      build.salvage(tower.active ? 4 : 2);
      vault.reward(
        random,
        progress: tower.active ? tower.progress : 1,
        guaranteed: tower.trial && tower.elite,
      );
    }
    if (!boss && farm && ++vault.farmKills >= 40) {
      vault.farmKills = 0;
      vault.reward(random, progress: 1, guaranteed: false);
    }
    if (tower.active) {
      final loot = drop(tower.floor, minimum: tower.minimum);
      note = '第 ${tower.floor} 层首通 · ${tower.reward} · $loot';
      if (tower.trial) {
        tower.streak++;
        tower.best = max(tower.streak, tower.best);
        tower.report = '第 ${tower.floor} 层 · ${tower.elapsed} 秒破阵 · $loot';
        tower.draft(random);
      }
      tower.cleared++;
      tower.reset(running: true);
      return;
    }
    note = '击退${stages[stage].$3}  ${reward > 0 ? "+$reward 铜钱" : '军资积累中'}';
    if (boss || random.nextInt(build.learned.contains(7) ? 2 : 4) == 0) {
      note = drop(difficulty, minimum: boss ? 1 : 0);
    }
    elapsed = damage = 0;
    if (boss) {
      wave = 0;
      if (++stage == stages.length) {
        round++;
        stage = 0;
      }
      note = '进入${stages[stage].$2} · $note';
    } else {
      wave = farm ? 0 : wave + 1;
    }
  }

  String drop(int depth, {int minimum = 0}) {
    final i = random.nextInt(16);
    final grade = build.draw(random, minimum: minimum);
    bestDrop = max(bestDrop, grade);
    final value = 2 + random.nextInt(5) + depth * 2 + (boss ? 5 : 0);
    final old = build.dust * 15 + build.scraps;
    final kept = build.loot(i, value, random, grade: grade);

    final name = '${grades[grade]} · ${sets[i ~/ 4]}${slots[i % 4]}';
    final line = kept
        ? '$name → 攻击 +${build.attack(i)}'
        : '$name · 分解 +${build.dust * 15 + build.scraps - old} 铁屑';
    if (kept || grade >= 3) {
      build.history.insert(
        0,
        '${tower.active ? "塔 ${tower.floor} 层" : "主线 ${stage + 1}"}   $line',
      );
      if (build.history.length > 20) build.history.removeLast();
    }
    return line;
  }
}
