import '../world/balance.dart';
import '../world/campaign.dart';

class Tower {
  int cleared = 0, damage = 0, elapsed = 0;
  bool active = false;
  int get floor => cleared + 1;
  bool get elite => floor % 5 == 0;
  int get hp =>
      (120 + 45 * floor + 9 * floor * floor) *
      (elite ? 3 : 2) *
      (100 + towerBonus(floor)) ~/
      200;
  int get attack => cleared * 2;
  int get coins => cleared ~/ 5 * 10;
  int get burst => cleared ~/ 10 * 25;
  int get minimum => floor % 10 == 0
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
    active = running;
  }
}
