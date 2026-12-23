import 'package:sanguo/application/game_session.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:sanguo/domain/game.dart';

void main() {
  test('v2 inventories retain stats and default to floor one', () {
    final g = Game(3);
    g.build.loot(0, 23, g.random);
    final old = jsonDecode(g.save(0)) as Map;
    old.remove('tower');
    for (final key in ['quality', 'dust', 'dry', 'history']) {
      old['build'].remove(key);
    }
    final h = SaveCodec.decode(jsonEncode(old), 0);
    expect(h.gear, g.gear);
    expect(h.power, g.power);
    expect(h.tower.floor, 1);
  });
  test('merge, pity, salvage, forge, multi-affix stats', () {
    final g = Game(5);
    final b = g.build;
    b.loot(0, 20, g.random);
    b.loot(0, 1, g.random, grade: 4);
    expect(b.items[0], 20);
    expect(b.attack(0), 40);
    b.loot(0, 30, g.random);
    expect(b.quality[0], 4);
    b.traits[0] = 0;
    expect(b.stat(1), 5);
    expect(b.stat(2), 4);
    b.loot(0, 1, g.random, grade: 3);
    expect(b.dust, 0);
    expect(b.scraps, 10);
    b.dry = 99;
    expect(b.draw(g.random), greaterThanOrEqualTo(4));
    expect(b.dry, 0);
    b.dust = 800;
    b.forge(0);
    b.forge(0);
    expect(b.dust, 0);
    expect(b.quality[0], 5);
    expect(SaveCodec.decode(g.save(5), 5).build.quality[0], 5);
  });
  test('independent campaign and tower state with timeout', () {
    final g = Game()
      ..wave = 3
      ..damage = 7
      ..elapsed = 2
      ..toggleTower();
    g.tower.cleared = 1;
    g.tick();
    final h = SaveCodec.decode(g.save(10), 10);
    expect(h.tower.damage, 12);
    h.toggleTower();
    expect([h.damage, h.wave, h.elapsed], [7, 3, 2]);
    h.toggleTower();
    h.catchUp(11);
    expect(h.tower.active, false);
    expect(h.tower.cleared, 1);
    expect([h.damage, h.wave, h.elapsed], [7, 3, 2]);
  });
  test('offline 10 floors, milestone and permanent bonuses', () {
    final g = Game()
      ..stage = 5
      ..toggleTower();
    g.levels[0] = 5000;
    final h = SaveCodec.decode(g.save(1), 11);
    expect(h.tower.cleared, 10);
    expect(h.stage, 5);
    expect(h.tower.attack, 20);
    expect(h.tower.coins, 20);
    expect(h.tower.burst, 25);
    expect(h.build.quality.any((q) => q >= 4), true);
    h.toggleTower();
    expect(h.coins, h.build.coins + 20);
    expect(h.burst, h.build.burst + 25);
    expect(h.power, greaterThan(24000));
  });
  testWidgets('forge and start tower', (t) async {
    final g = Game(2);
    g.build.loot(0, 12, g.random, grade: 4);
    g.build.dust = 800;
    g.tower.cleared = 9;
    SharedPreferences.setMockInitialValues({'campaign1': g.save(now + 5)});
    await t.pumpWidget(
      Campaign(LocalStore(await SharedPreferences.getInstance())),
    );
    await t.tap(find.text('军械'));
    await t.pump();
    await t.tap(find.textContaining('升神话'));
    await t.pump();
    expect(find.text('最高品质'), findsOneWidget);
    await t.tap(find.text('无尽塔'));
    await t.pump();
    await t.tap(find.text('开始爬塔'));
    await t.pump();
    expect(find.text('回主线'), findsOneWidget);
  });
}
