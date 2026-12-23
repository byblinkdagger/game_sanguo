const bossSeconds = 12;
const idleLimit = 8 * 60 * 60;
const horsePrices = [300, 1800, 5000, 12000, 0];
const missionKills = 60;
const missionCoins = 25;
int trainingCost(int hero, int level) => level == 0
    ? (hero < 3 ? 100 + hero * 20 : 500 + hero * hero * 25)
    : level * (30 + level * 2);
int killCents({
  required int stage,
  required int? floor,
  required bool boss,
  required bool farm,
}) => floor != null
    ? 5000 + floor * 200
    : boss
    ? 800 + stage * 30
    : farm
    ? 25 + stage * 3
    : 100 + stage * 10;

// Depth is zero-based and includes previous campaigns.
int campaignBonus(int depth, bool boss) {
  final steps = (depth - 11).clamp(0, 11);
  return steps * (boss ? 3 : 2);
}

int towerBonus(int floor) => (floor - 20).clamp(0, 20);
