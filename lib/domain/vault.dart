import 'dart:math';
import '../world/treasures.dart';

class Vault {
  static const pity = 18;
  final ranks = List.filled(Relic.values.length, 0);
  static const capacity = 12;
  int energy = 0;
  bool armed = false, unleashed = false;
  bool get ready => active >= 0 && energy >= capacity && !armed;
  void unleash() {
    if (!ready) return;
    armed = true;
    energy = 0;
  }

  int active = -1, dry = 0, strikes = 0;
  final Set<int> unread = {};
  Relic? flash, proc;
  int glow = 0, frenzy = 0, farmKills = 0;
  int get found => ranks.where((n) => n > 0).length;
  bool get complete => ranks.every((n) => n >= 3);
  int get remaining => found == 0 ? 1 : pity - dry;
  void equip(int i) {
    if (ranks[i] > 0) {
      active = i;
      unread.remove(i);
    }
  }

  void reward(
    Random random, {
    required int progress,
    required bool guaranteed,
  }) {
    dry += progress;
    if (!guaranteed && found != 0 && dry < pity && random.nextInt(100) >= 6) {
      return;
    }
    dry = 0;
    energy = capacity;
    if (complete) {
      frenzy = 30;
      glow = 3;
      flash = null;
      return;
    }
    final lowest = ranks.reduce(min);
    final pool = Relic.values.where((r) => ranks[r.index] == lowest).toList();
    final r = found == 0 ? Relic.seal : pool[random.nextInt(pool.length)];
    ranks[r.index]++;
    if (active < 0) active = r.index;
    unread.add(r.index);
    flash = r;
    glow = 3;
  }

  int trigger({
    required int hit,
    required int power,
    required bool skill,
    required bool hero,
    required bool crit,
  }) {
    if (glow > 0) glow--;

    proc = null;
    unleashed = armed;
    armed = false;
    if (active < 0) return 0;
    final r = Relic.values[active];
    strikes = (strikes + 1) % 5;
    final fire = switch (r) {
      Relic.seal => strikes == 0,
      Relic.scroll => hero,
      Relic.mirror => crit,
      Relic.fan => skill,
    };
    if (!unleashed) energy = min(capacity, energy + 1);
    if (!fire && !unleashed) return 0;
    proc = r;
    final rate = r.rate(ranks[active]) * (unleashed ? 2 : 1);
    return (r == Relic.mirror ? hit : power) * rate ~/ 100;
  }
}
