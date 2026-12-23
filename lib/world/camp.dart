// Permanent indexes match the mount IDs and talent paths in the original save.
const ridingSkills = [
  ('徒步', '不触发骑术'),
  ('运粮', '铜钱'),
  ('护主', '战法倍率'),
  ('疾影', '暴击率'),
  ('踏阵', '首领攻击'),
];
const ridingRates = [0, 8, 15, 2, 5];
const mastery = [('摧锋', '暴伤 +50%'), ('连营', '武将技追加 110%'), ('精炼', '分解铁屑翻倍')];
const talentThresholds = [30, 60, 90, 600, 2400];

enum OrderType {
  story('征战', '通关战役', 'map', [1, 4, 8, 12, 18, 23, 46, 69]),
  climb('登楼', '攻克塔层', 'flag', [1, 5, 10, 20, 35, 50, 75, 100]),
  damage('扬威', '单次暴击', 'sword', [
    300,
    1000,
    3000,
    6000,
    10000,
    20000,
    40000,
    80000,
  ]),
  heroes('聚贤', '集结武将', 'users', [3, 5, 7, 9, 11, 13, 15, 18]);

  const OrderType(this.name, this.goal, this.icon, this.targets);
  final String name, goal, icon;
  final List<int> targets;
}
