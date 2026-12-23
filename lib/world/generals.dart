const heroes = [
  '刘备',
  '关羽',
  '张飞',
  '赵云',
  '曹操',
  '夏侯惇',
  '孙策',
  '周瑜',
  '诸葛亮',
  '吕布',
  '貂蝉',
  '张辽',
  '郭嘉',
  '孙权',
  '黄盖',
  '黄忠',
  '马超',
  '姜维',
];
const mounts = ['步行', '黄骠马', '的卢', '绝影', '赤兔'];

enum Formation {
  fire('烽火连营'),
  ship('火舟冲阵'),
  peach('桃园三誓'),
  cavalry('铁骑破阵'),
  stars('七星连珠'),
  petals('月下飞花'),
  tide('怒涛奔袭'),
  blades('虎啸刀阵');

  final String name;
  const Formation(this.name);
}

typedef Bond = (String, List<int>, int, Formation);
const bonds = <Bond>[
  ('凤仪亭', [9, 10], 35, Formation.petals),
  ('白狼山', [11, 12], 32, Formation.cavalry),
  ('苦肉计', [7, 14], 32, Formation.ship),
  ('江东基业', [6, 13], 28, Formation.tide),
  ('五虎锋芒', [3, 15, 16], 48, Formation.blades),
  ('北伐遗志', [8, 17], 36, Formation.cavalry),
  ('桃园结义', [0, 1, 2], 30, Formation.peach),
  ('长坂救主', [0, 3], 15, Formation.cavalry),
  ('魏武亲卫', [4, 5], 25, Formation.blades),
  ('江东双璧', [6, 7], 25, Formation.blades),
  ('隆中对', [0, 8], 20, Formation.stars),
  ('赤壁联军', [7, 8], 30, Formation.fire),
];
// Order matches the permanent save IDs in this file.
typedef General = ({
  String skill,
  String effect,
  String passive,
  String arm,
  String mastery,
});
const generals = <General>[
  (
    skill: '仁德同心',
    effect: '追加 90%，每组羁绊再加 70%',
    passive: '仁望 · 每位队友加 5% 攻击',
    arm: '雌雄双股剑',
    mastery: '每阶每组羁绊再加 25%',
  ),
  (
    skill: '青龙偃月',
    effect: '追加 140%，敌半血以下再加 150%',
    passive: '武圣 · 对首领暴击率 +12%',
    arm: '青龙偃月刀',
    mastery: '每阶斩杀线提高 10 个百分点',
  ),
  (
    skill: '当阳断喝',
    effect: '追加 125%，接下来 3 秒攻击 +25%',
    passive: '燕威 · 普攻倍率 +20%',
    arm: '丈八蛇矛',
    mastery: '每阶战吼攻击再加 10%',
  ),
  (
    skill: '七进七出',
    effect: '七枪合击，每枪 24%，暴击再加 12%',
    passive: '龙胆 · 每级坐骑加 3% 暴击率',
    arm: '龙胆亮银枪',
    mastery: '每阶每枪再加 5%',
  ),
  (
    skill: '挟令诸侯',
    effect: '追加 110%，每点已用天赋再加 20%',
    passive: '屯田 · 战斗铜钱 +20%',
    arm: '倚天剑',
    mastery: '每阶每点天赋再加 8%',
  ),
  (
    skill: '拔矢啖睛',
    effect: '追加 120%，本场每秒再加 18%',
    passive: '刚烈 · 战斗第 4 秒起攻击 +18%',
    arm: '麒麟牙',
    mastery: '每阶每秒再加 6%',
  ),
  (
    skill: '霸王突阵',
    effect: '追加 150%，敌满血再加 150%',
    passive: '骁勇 · 对满血目标攻击 +18%',
    arm: '霸王烈枪',
    mastery: '每阶突阵再加 45%',
  ),
  (
    skill: '赤壁焚江',
    effect: '追加 100%，每 10% 战法倍率加 4%',
    passive: '火计 · 战法倍率 +55%',
    arm: '古锭刀',
    mastery: '每阶每 10% 战法再加 1%',
  ),
  (
    skill: '八阵借风',
    effect: '追加 155%，战法冷却减少 2 秒',
    passive: '观星 · 每点谋略天赋加 25% 战法倍率',
    arm: '白羽扇',
    mastery: '每阶再减少 1 秒冷却',
  ),
  (
    skill: '无双乱舞',
    effect: '追加 200%，赤兔在队再加 100%',
    passive: '飞将 · 全队暴伤 +40%',
    arm: '方天画戟',
    mastery: '每阶无双再加 50%',
  ),
  (
    skill: '闭月连环',
    effect: '追加 125%，接下来 3 秒暴击率 +30%',
    passive: '离间 · 每组羁绊加 6% 暴击率',
    arm: '闭月双环',
    mastery: '每阶连环暴击率再加 10%',
  ),
  (
    skill: '威震逍遥津',
    effect: '追加 130%，首领战再加 140%',
    passive: '突袭 · 首领战前 3 秒攻击 +25%',
    arm: '钩镰月牙戟',
    mastery: '每阶对首领再加 60%',
  ),
  (
    skill: '十胜十败',
    effect: '追加 110%，每 1% 暴击率再加 2%',
    passive: '鬼才 · 全队暴击率 +10%',
    arm: '十胜策',
    mastery: '每阶再加暴击率的 50%',
  ),
  (
    skill: '坐断东南',
    effect: '追加 130%，每套两件以上装备加 60%',
    passive: '制衡 · 每种已穿套装加 4% 攻击',
    arm: '吴王剑',
    mastery: '每阶每套再加 30%',
  ),
  (
    skill: '苦肉火舟',
    effect: '追加 140%，战法冷却中再加 130%',
    passive: '诈降 · 战法冷却中普攻倍率 +35%',
    arm: '断浪铁鞭',
    mastery: '每阶火舟再加 45%',
  ),
  (
    skill: '定军穿杨',
    effect: '追加 160%，半血以下本击必暴',
    passive: '老当益壮 · 本场每秒暴伤 +8%',
    arm: '落日弓',
    mastery: '每阶穿杨再加 55%',
  ),
  (
    skill: '西凉铁骑',
    effect: '追加 130%，每级坐骑再加 40%',
    passive: '马术 · 每级坐骑加 5% 攻击',
    arm: '虎头湛金枪',
    mastery: '每阶每级坐骑再加 15%',
  ),
  (
    skill: '九伐中原',
    effect: '追加 115%，每次连放加 35%，最多四层',
    passive: '继志 · 塔内攻击 +20%',
    arm: '麒麟长枪',
    mastery: '每阶每层再加 15%',
  ),
];
const smithCoins = [500, 2400, 8000];
const smithIron = [8, 45, 160];
