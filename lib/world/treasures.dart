// Append only. Save files identify relics and tactics by index.
enum Relic {
  seal('传国玉玺', '王命', '每 5 击追加攻击', 180, 50),
  scroll('太平要术', '天雷', '武将技追加攻击', 120, 45),
  mirror('照胆镜', '破军', '暴击追加本次伤害', 50, 15),
  fan('朱雀羽扇', '焚天', '战法追加攻击', 300, 80);

  const Relic(this.name, this.move, this.rule, this.base, this.step);
  final String name, move, rule;
  final int base, step;
  int rate(int rank) => base + step * (rank - 1);
  String effect(int rank) => '$rule ${rate(rank)}%';
}

enum Stance {
  spear('锋矢', '前 4 秒伤害 +65%'),
  wings('雁行', '暴击率 +22%'),
  line('长蛇', '每秒伤害递增 5%');

  const Stance(this.name, this.tip);
  final String name, tip;
}

enum Tactic {
  ambush('奇袭', '前 3 秒伤害 +90%'),
  focus('会心', '暴击率 +20%'),
  echo('连环', '武将技触发时伤害 +70%'),
  siege('攻坚', '全程伤害 +25%'),
  rally('背水', '第 7 秒起伤害 +80%'),
  gamble('破釜', '伤害 +65% · 时限减 2 秒'),
  spoils('探宝', '奇珍进度 +3 · 伤害 −10%');

  const Tactic(this.name, this.tip);
  final String name, tip;
}

enum Defense {
  wall('铁壁', '前 4 秒减伤 55%'),
  rage('狂怒', '第 7 秒起减伤 50%'),
  veil('迷阵', '非暴击减伤 30%');

  const Defense(this.name, this.tip);
  final String name, tip;
}
