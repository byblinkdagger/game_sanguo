import 'state.dart';
import '../world/title.dart';
import '../world/generals.dart';

class Honor {
  final String name, goal;
  final int current, target;
  const Honor(this.name, this.goal, this.current, this.target);
  bool get earned => current >= target;
  String get progress => '$goal · $current/$target';
}

extension Honors on GameState {
  List<Honor> get honors => [
    Honor('桃园结义', '集齐刘关张', levels.take(3).where((n) => n > 0).length, 3),
    Honor('千军辟易', '单次暴击伤害', bestCrit, 1000),
    Honor('一击破万', '单次暴击伤害', bestCrit, 10000),
    Honor('破阵斩将', '破阵一击击败守将', counterKills, 1),
    Honor('连破五关', '试炼最高连破层数', tower.best, 5),
    Honor('凌云之志', '登塔通关层数', tower.cleared, 30),
    Honor('神兵天降', '获得神话装备种类', build.quality.where((v) => v >= 5).length, 1),
    Honor('奇珍满堂', '集齐三星奇珍', vault.ranks.where((v) => v == 3).length, 4),
    Honor('赤兔追风', '驯服坐骑数', ownedMount, mounts.length - 1),
    Honor('天下归心', '招募武将数', levels.where((v) => v > 0).length, heroes.length),
    Honor('一统三国', '通关主线次数', round, 1),
  ];
  int get earnedCount => honors.where((h) => h.earned).length;
  HonorCard? cardFor(Honor honor) {
    if (!honor.earned) return null;
    return HonorCard(
      honor,
      List.unmodifiable(team),
      tower.cleared,
      kills,
      earnedCount,
      honors.length,
    );
  }
}

// Freeze the visible record when the dialog opens, even as the session keeps ticking.
class HonorCard {
  final Honor honor;
  final List<int> team;
  final int floor, kills, unlocked, total;
  const HonorCard(
    this.honor,
    this.team,
    this.floor,
    this.kills,
    this.unlocked,
    this.total,
  );
  String get lineup => team.map((i) => heroes[i]).join('、');
  String get text =>
      '【$gameTitle · ${honor.name}】\n${honor.goal} · ${honor.current}\n当前阵容 · $lineup\n无尽塔 $floor 层 · 累计击退 $kills 人 · 成就 $unlocked/$total\n你解锁了哪一枚？';
}
