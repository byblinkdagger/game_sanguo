import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/world/camp.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:sanguo/ui/shared/battle_audio.dart';

void main() {
  test('旧存档解锁与出战分离，骑术只在换乘后生效', () {
    final legacy = Game(0)..mount = 4;
    legacy.build.learn(0, 0);
    final old = jsonDecode(legacy.save(100)) as Map;
    old.removeWhere(
      (k, _) =>
          ['sound', 'feed', 'horseRanks', 'stable', 'orderTiers'].contains(k),
    );
    old['build'].remove('plans');
    final g = SaveCodec.decode(jsonEncode(old), 100);
    expect(g.sound, false);
    expect(g.build.learned, {0});
    g
      ..switchMount(1)
      ..gold = 20000
      ..feed = 30;
    final coins = g.coins;
    for (int i = 0; i < 5; i++) {
      g.drill(1);
    }
    expect(g.feed, 0);
    expect(g.coins, coins + 40);
    g
      ..switchMount(0)
      ..sound = true;
    final r = SaveCodec.decode(g.save(100), 100);
    expect(r.ownedMount, 4);
    expect(r.mount, 0);
    expect(r.coins, coins);
    expect(r.sound, true);
    r.switchMount(1);
    expect(r.coins, coins + 40);
    r.switchMount(4);
    expect(r.mount, 4);
    expect(r.canRide, false);
  });
  test('军令逐阶领取，重启不重复发放', () {
    final g = Game(0)
      ..kills = 120
      ..stage = 1;
    g
      ..claim()
      ..claim();
    expect(g.feed, 2);
    g
      ..collectOrder(OrderType.story)
      ..collectOrder(OrderType.story);
    expect(g.feed, 4);
    expect(g.build.dust, 1);
    final r = SaveCodec.decode(g.save(100), 100);
    expect(r.orderFor(OrderType.story).tier, 1);
    expect(r.orderFor(OrderType.story).ready, false);
    r.bestCrit = 90000;
    for (int i = 0; i < 10; i++) {
      r.collectOrder(OrderType.damage);
    }
    expect(r.orderFor(OrderType.damage).complete, true);
    expect(r.feed, 48);
  });
  test('绝学互斥、逐点撤销与配点跨存档', () {
    final g = Game(1)..kills = 2400;
    final b = g.build;
    expect(b.budget(90), 5);
    expect(b.budget(600), 6);
    for (final i in [0, 1, 2, 3, 4, 5, 9]) {
      b.learn(i, g.kills);
    }
    expect(b.available(10), false);
    b.savePlan(1);
    b.refund(2);
    expect(b.learned.length, 7);
    b
      ..refund(9)
      ..learn(10, g.kills)
      ..savePlan(0);
    final c = SaveCodec.decode(g.save(50), 50).build;
    c.usePlan(1, g.kills);
    expect(c.learned.contains(9), true);
    expect(c.learned.contains(10), false);
    c.usePlan(0, g.kills);
    expect(c.learned.contains(10), true);
  });
  test('离线跳过音效，奇珍优先于暴击', () {
    final g = Game(8)..catchUp(1);
    expect(BattleAudio.cue(g, 0), isNull);
    g
      ..sequence = 2
      ..critical = true;
    expect(BattleAudio.cue(g, 1), 'critical');
    g.vault.glow = 3;
    expect(BattleAudio.cue(g, 1), 'loot');
  });
}
