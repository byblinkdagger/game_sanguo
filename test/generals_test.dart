import 'package:sanguo/application/game_session.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/world/generals.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('all generals cast and forge, save rotation and weapon ranks', () {
    expect(generals.length, heroes.length);
    expect(generals.map((g) => g.arm).toSet().length, 18);
    for (int i = 0; i < heroes.length; i++) {
      final g = Game(i)
        ..stage = 22
        ..team = [i]
        ..gold = 12000;
      g.levels[i] = 1;
      g.build.dust = 250;
      for (int n = 0; n < 4; n++) {
        g.smith(i);
      }
      expect(g.ranks[i], 3);
      expect(g.gold, 1100);
      expect(g.build.dust, 37);
      g.catchUp(3);
      expect(g.artist, -1);
      final h = SaveCodec.decode(g.save(10), 11);
      expect(h.artist, i);
      expect(h.hit, greaterThan(h.power));
      expect(h.ranks[i], 3);
    }
  });
  test('select caster, buff, passive and talent interactions', () {
    final g = Game(0)
      ..stage = 21
      ..train(1)
      ..train(2)
      ..order(2);
    final before = g.power;
    g.catchUp(4);
    expect(g.artist, 2);
    expect(g.power, greaterThan(before));
    g.catchUp(4);
    expect(g.artist, 0);
    expect(g.power, before);
    g.team = [7, 8, 14];
    g.build.learn(3, 0);
    expect(g.burst, 380);
    g.toggleAuto();
    g.tick();
    g.order(8);
    g.catchUp(4);
    expect(g.build.cooldown, 2);
    g.team = [3, 16];
    g.mount = 4;
    expect(g.crit, greaterThanOrEqualTo(27));
    expect(g.extraAttack, 20);
  });
  test(
    'v3 saves retain currency and claimed missions without double payment',
    () {
      final g = Game()
        ..kills = 201
        ..claims = 10;
      g.build.dust = 81;
      final map = jsonDecode(g.save(0)) as Map;
      map.remove('ranks');
      map.remove('legacyKills');
      map.remove('rotation');
      final h = SaveCodec.decode(jsonEncode(map), 0);
      h.claim();
      expect(h.gold, 300);
      expect(h.build.dust, 81);
      expect(h.goal, 260);
    },
  );
  test('farm coins and fragments survive save boundaries', () {
    final g = Game(7)..farm = true;
    g.levels[0] = 100;
    g.tick();
    expect(g.gold, 300);
    final h = SaveCodec.decode(g.save(0), 3);
    expect(h.gold, 301);
    h.build.scraps = 14;
    h.build.salvage(1);
    expect(h.build.scraps, 0);
    h.kills = 180;
    h.claim();
    h.claim();
    expect(h.gold, 376);
  });
  testWidgets('18 skill effects and mounted portraits render', (t) async {
    for (int i = 0; i < 18; i++) {
      final g = Game(i)
        ..mount = 1 + i % 4
        ..team = [i]
        ..charge = 1
        ..stage = 20;
      g.levels[i] = 2;
      SharedPreferences.setMockInitialValues({'campaign1': g.save(now + 5)});
      await t.pumpWidget(
        Campaign(
          LocalStore(await SharedPreferences.getInstance()),
          key: ValueKey(i),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 450));
      expect(
        find.textContaining('${heroes[i]} · ${generals[i].skill}'),
        findsOneWidget,
      );
    }
  });
}
