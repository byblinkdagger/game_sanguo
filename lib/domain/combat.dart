import 'dart:math';
import '../world/balance.dart';
import '../world/equipment.dart';
import 'state.dart';
import 'rewards.dart';

mixin Combat on GameState, Rewards {
  // Skill damage is added to this tick. A team-wide crit rolls once for multi-hit moves.
  int technique(int i) {
    final r = ranks[i];
    if (i == 2) shout = 4;
    if (i == 10) charm = 4;
    if (i == 8) build.cooldown = max(0, build.cooldown - 2 - r);
    final amount = switch (i) {
      0 => 90 + links * (70 + 25 * r),
      1 => 140 + (damage * 100 >= hp * (50 - r * 10) ? 150 : 0),
      2 => 125,
      3 => 7 * (24 + 5 * r + (critical ? 12 : 0)),
      4 => 110 + build.learned.length * (20 + 8 * r),
      5 => 120 + elapsed * (18 + 6 * r),
      6 => 150 + (damage == 0 ? 150 : 0) + 45 * r,
      7 => 100 + burst ~/ 10 * (4 + r),
      8 => 155,
      9 => 200 + (mount == 4 ? 100 : 0) + 50 * r,
      10 => 125,
      11 => 130 + (boss ? 140 + 60 * r : 0),
      12 => 110 + crit * (4 + r) ~/ 2,
      13 =>
        130 +
            [
                  for (int j = 0; j < 4; j++)
                    if (build.count(j) >= 2) 1,
                ].length *
                (60 + 30 * r),
      14 => 140 + (build.cooldown > 0 ? 130 : 0) + 45 * r,
      15 => 160 + 55 * r,
      16 => 130 + mount * (40 + 15 * r),
      17 => 115 + expeditions * (35 + 15 * r),
      _ => 0,
    };
    if (i == 17) expeditions = min(4, expeditions + 1);
    return amount + (build.learned.contains(10) ? 110 : 0);
  }

  void toggleAuto() => build.auto = !build.auto;

  void tick() {
    if (tower.drafting) return;
    if (build.cooldown > 0) build.cooldown--;
    elapsed++;
    if (charm > 0) charm--;
    if (shout > 0) shout--;
    int who = -1;
    if (--charge == 0) {
      who = next;
      turn = (turn + 1) % team.length;
      charge = 4;
    }
    strike(build.auto && build.cooldown == 0, who);
  }

  void strike(bool skill, [int who = -1]) {
    sequence++;
    artist = who;
    special = skill;
    lastBond = skill ? nextBond : null;
    if (lastBond != null) bondTurn++;

    critical = random.nextInt(100) < crit || (who == 15 && damage * 2 >= hp);
    final base = power;
    if (skill) build.cooldown = build.learned.contains(4) ? 5 : 8;
    final multiplier =
        (skill ? burst : normal) + (who >= 0 ? technique(who) : 0);
    critPercent = critical
        ? 200 +
              (build.learned.contains(9) ? 50 : 0) +
              (has(9) ? 40 : 0) +
              (has(15) ? 8 * elapsed : 0)
        : 100;
    hit = base * multiplier * critPercent ~/ 10000;
    hit += vault.trigger(
      hit: hit,
      power: base,
      skill: skill,
      hero: who >= 0,
      crit: critical,
    );
    if (vault.frenzy > 0) {
      vault.frenzy--;
      hit = hit * 3 ~/ 2;
    }
    hit = tower.modify(hit, crit: critical, hero: who >= 0);
    damage += hit;
    defeated = damage >= hp;
    lastCounter = tower.broke;
    if (critical) bestCrit = max(bestCrit, hit);
    if (defeated && lastCounter) counterKills++;
    resolveStrike();
  }

  void resolveStrike() {
    if (damage < hp) {
      if (boss && elapsed >= tower.limit) {
        if (tower.active) {
          note = '第 ${tower.floor} 层超时 · 已返回主线，提升战力后可重试';
          if (tower.trial) {
            tower.report =
                '第 ${tower.floor} 层 · ${tower.defense.name}阻击 · 差 ${hp - damage} 兵力 · 连破 ${tower.streak} 层';
            note = tower.report;
            tower.leave();
          } else {
            tower.reset(running: false);
          }
          return;
        }
        final target = (hp / bossSeconds).ceil();
        wave = damage = elapsed = 0;
        note = '首领超时，重新刷兵 · 建议秒伤 $target';
      }
      return;
    }
    finishEnemy();
  }

  void catchUp(int seconds) {
    bestDrop = -1;
    final floors = tower.cleared;
    final before = gold;
    final relics = vault.ranks.reduce((a, b) => a + b);
    final count = seconds.clamp(0, idleLimit);
    for (int i = 0; i < count && !tower.drafting; i++) {
      tick();
    }
    silentSequence = sequence;
    if (count == 0) note = '战斗继续 · 打开养成面板也能自动刷宝';
    if (count > 0) {
      summary =
          '离线 ${count}s  +${gold - before} 铜  ·  登塔 ${tower.cleared - floors} 层  ·  ${bestDrop < 0 ? "无掉落" : "最高 ${grades[bestDrop]}"}';
      final gains = vault.ranks.reduce((a, b) => a + b) - relics;
      if (gains > 0) summary += ' · 奇珍 ×$gains';
      if (tower.drafting) summary += ' · 待选军略';
      note = summary;
    }
  }
}
