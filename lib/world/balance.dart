const bossSeconds = 12;
const idleLimit = 8 * 60 * 60;
const horsePrices = [300, 6500, 24000, 68000, 0];
const horseStages = [0, 5, 10, 15, 0];
// Number of campaign victories required. Indices match the permanent hero IDs.
const recruits = <({int wins, int coins})>[
  (wins: 0, coins: 0),
  (wins: 0, coins: 120),
  (wins: 0, coins: 140),
  (wins: 4, coins: 3200),
  (wins: 5, coins: 6800),
  (wins: 2, coins: 1800),
  (wins: 3, coins: 2600),
  (wins: 9, coins: 12500),
  (wins: 11, coins: 26000),
  (wins: 6, coins: 18000),
  (wins: 6, coins: 8600),
  (wins: 12, coins: 22000),
  (wins: 7, coins: 11500),
  (wins: 9, coins: 15000),
  (wins: 8, coins: 9800),
  (wins: 13, coins: 28000),
  (wins: 10, coins: 20500),
  (wins: 18, coins: 42000),
];
const missionKills = 60;
const missionCoins = 25;
int trainingCost(int hero, int level) => level == 0
    ? recruits[hero].coins
    : level * (50 + level * 6 + level ~/ 10 * 25);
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

// First two floors teach the mode. Elite guardians get a separate spike.
int towerBonus(int floor) =>
    (floor - 2).clamp(0, 20) * 3 +
    (floor - 22).clamp(0, 40) +
    (floor % 5 == 0 ? 12 : 0);
