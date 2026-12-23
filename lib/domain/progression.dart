import 'dart:math';
import '../world/generals.dart';
import '../world/balance.dart';
import 'state.dart';

mixin Progression on GameState {
  void order(int i) {
    if (team.contains(i)) turn = team.indexOf(i);
  }

  void lead(int i) {
    if (!team.contains(i)) return;
    team.remove(i);
    team.insert(0, i);
    turn = 0;
  }

  bool canSmith(int i) {
    final r = ranks[i];
    return levels[i] > 0 &&
        r < 3 &&
        gold >= smithCoins[r] &&
        build.dust >= smithIron[r];
  }

  void smith(int i) {
    if (!canSmith(i)) return;
    final r = ranks[i]++;
    gold -= smithCoins[r];
    build.dust -= smithIron[r];
  }

  void toggleTower() {
    if (tower.trial) {
      tower.leave();
      note = '已撤军 · 保留首通层数，军略清空';
      return;
    }
    tower.active = !tower.active;
    note = tower.active ? '限时 12 秒 · 击败守将自动登楼' : '已返回主线 · 塔内进度保留';
  }

  void reforge(int i) {
    if (gold < 60 || build.items[i] == 0) return;
    gold -= 60;
    build.traits[i] = (build.traits[i] + 1) % 4;
  }

  int get goal => legacyKills + (claims + 1) * missionKills;
  int get horseCost => horsePrices[ownedMount];
  int get horseWins => horseStages[ownedMount];
  bool get canRide =>
      ownedMount < mounts.length - 1 &&
      difficulty >= horseWins &&
      gold >= horseCost;
  int requiredWins(int i) => levels[i] > 0 ? 0 : recruits[i].wins;
  bool canTrain(int i) => difficulty >= requiredWins(i) && gold >= cost(i);
  int cost(int i) => trainingCost(i, levels[i]);
  void train(int i) {
    if (!canTrain(i)) return;
    gold -= cost(i);
    if (++levels[i] == 1 && team.length < 3) team.add(i);
    note = '${heroes[i]} 已达 Lv.${levels[i]}';
  }

  void toggle(int i) {
    if (team.contains(i)) {
      if (team.length > 1) {
        team.remove(i);
        turn = 0;
        if (i == 17) expeditions = 0;
        if (i == 2) shout = 0;
        if (i == 10) charm = 0;
      }
    } else if (team.length < 3 && levels[i] > 0) {
      team.add(i);
    }
  }

  void ride() {
    if (canRide) {
      gold -= horseCost;
      mount = ownedMount + 1;
      stable = mount;
    }
  }

  int get pending => max(0, (kills - legacyKills) ~/ missionKills - claims);
  void claim() {
    if (kills >= goal) {
      final n = pending;
      gold += missionCoins * n;
      claims += n;
      feed += n;
      note = '军令达成，获得 ${missionCoins * n} 铜钱 · +$n 草料';
    }
  }

  void changeMode() {
    if (tower.active) return;
    farm = !farm;
    wave = elapsed = damage = 0;
  }
}
