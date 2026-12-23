import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:sanguo/domain/game.dart';

void main() {
  test('party, bonds, loot and offline progress', () {
    final g = Game(3)
      ..train(1)
      ..train(2);
    expect(g.bonus, 30);
    final h = SaveCodec.decode(g.save(0), 100);
    expect(h.stage, greaterThan(0));
    expect(h.gear.any((e) => e > 0), true);
    h.toggle(2);
    expect(h.bonus, 0);
  });
  test('farm and boss timeout', () {
    final g = Game(2)
      ..stage = 12
      ..wave = 4;
    g.catchUp(12);
    expect(g.wave, 0);
    g.changeMode();
    g.catchUp(500);
    expect(g.stage, 12);
    expect(g.kills, greaterThan(0));
  });
  test('round transition, mount and mission', () {
    final g = Game(7)
      ..ride()
      ..stage = 22
      ..wave = 4
      ..kills = 59;
    g.levels[0] = 5000;
    g.tick();
    expect(g.mount, 1);
    expect([g.round, g.stage, g.wave], [1, 0, 0]);
    final before = g.gold;
    g.claim();
    g.claim();
    expect(g.gold, before + 25);
  });
  test('eight hour limit', () {
    final g = Game(1)..farm = true;
    g.levels[0] = 100;
    final h = SaveCodec.decode(g.save(0), 86400);
    expect(h.kills, 28800);
  });
  testWidgets('open panels and recruit', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      Campaign(LocalStore(await SharedPreferences.getInstance())),
    );
    await t.pump();
    for (final name in ['武将', '羁绊', '坐骑', '军械', '军令', '战役']) {
      await t.tap(find.text(name));
      await t.pump();
      if (name == '武将') {
        await t.tap(find.text('招募  120 铜'));
        await t.pump();
        expect(find.text('离队'), findsWidgets);
      }
      await t.tap(find.text('返回战场 ×'));
      await t.pump();
    }
  });
}
