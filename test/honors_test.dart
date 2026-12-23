import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/domain/honors.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:sanguo/world/balance.dart';
import 'package:sanguo/world/generals.dart';
import 'package:sanguo/ui/honors_page.dart';
import 'package:sanguo/ui/battle/critical_hit.dart';

void main() {
  test('campaign gates apply only to recruitment, not veteran upgrades', () {
    final g = Game()..gold = 999999;
    expect(recruits.length, heroes.length);
    for (int i = 3; i < heroes.length; i++) {
      g.stage = recruits[i].wins - 1;
      final before = g.gold;
      g.train(i);
      expect(g.levels[i], 0);
      expect(g.gold, before);
      g.stage++;
      g.train(i);
      expect(g.gold, before - recruits[i].coins);
      expect(g.levels[i], 1);
    }
    g.stage = 0;
    g.train(17);
    expect(g.levels[17], 2);
    expect(trainingCost(17, 10), 1350);
    expect(trainingCost(17, 20), 4400);
    g.ride();
    g.ride();
    expect(g.mount, 1);
    for (int i = 1; i < 4; i++) {
      g.stage = horseStages[i];
      g.ride();
      expect(g.mount, i + 1);
    }
    expect(g.canRide, false);
    expect(g.earnedCount, greaterThan(0));
  });
  test('tower ramps gradually with spikes on elite floors', () {
    expect([1, 2, 3, 5, 10, 20, 30, 65, 100].map(towerBonus), [
      0,
      0,
      3,
      21,
      36,
      66,
      80,
      112,
      112,
    ]);
  });
  test('record damage, counter kills and retroactive medals persist', () {
    final g = Game(9)
      ..team = [15, 9]
      ..gold = 1200;
    g.levels[15] = 1000;
    g.levels[9] = 1;
    g.tower.begin(g.random);
    g.tower.pick(g.tower.offers.first);
    g.elapsed = 3;
    g.charge = 1;
    g.damage = g.hp ~/ 2 + 1;
    g.tower.intercept();
    g.tick();
    expect(g.critical, true);
    expect(g.critPercent, 272);
    expect(g.bestCrit, g.hit);
    expect(g.lastCounter, true);
    expect(g.counterKills, 1);
    final h = SaveCodec.decode(g.save(0), 0);
    expect(h.bestCrit, g.hit);
    expect(h.counterKills, 1);
    expect(
      h.honors.where((h) => h.earned).map((h) => h.name),
      containsAll(['一击破万', '破阵斩将']),
    );
    final data = jsonDecode(g.save(0)) as Map
      ..remove('counterKills')
      ..remove('bestCrit');
    final old = SaveCodec.decode(jsonEncode(data), 0);
    expect(old.bestCrit, 0);
    expect(old.counterKills, 0);
    expect(old.levels, g.levels);
  });
  test(
    'achievement poster is a snapshot; locked achievements cannot be shared',
    () {
      final g = Game()
        ..train(1)
        ..train(2);
      expect(g.cardFor(g.honors.last), isNull);
      final card = g.cardFor(g.honors.first)!;
      g.team.clear();
      g.kills = 300;
      expect(card.text, contains('刘备、关羽、张飞'));
      expect(card.kills, 0);
    },
  );
  testWidgets('share renders PNG data for Android and returns to the dialog', (
    t,
  ) async {
    Uint8List? png;
    final g = Game()
      ..train(1)
      ..train(2);
    await t.pumpWidget(
      MaterialApp(
        home: HonorsPage(
          g,
          share: (bytes) async {
            png = bytes;
            return true;
          },
        ),
      ),
    );
    await t.tap(find.text('分享'));
    await t.pumpAndSettle();
    await t.tap(find.text('分享图片'));
    await t.pump();
    for (int i = 0; i < 30 && png == null; i++) {
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await t.pump();
    }
    expect(png, isNotNull);
    expect(png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(ByteData.sublistView(png!).getUint32(16), 1320);
    expect(t.takeException(), isNull);
  });
  testWidgets('poster and clipboard on a narrow phone', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'];
        }
        return null;
      },
    );
    final g = Game()
      ..train(1)
      ..train(2);
    await t.pumpWidget(MaterialApp(home: HonorsPage(g)));
    await t.tap(find.text('分享'));
    await t.pumpAndSettle();
    expect(find.text('分享图片'), findsNothing);
    await t.tap(find.text('复制文案'));
    await t.pumpAndSettle();
    expect(copied, contains('桃园结义'));
    expect(t.takeException(), isNull);
  });
  testWidgets('large pixel critical hits with and without particles', (
    t,
  ) async {
    for (final fx in [true, false]) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                CriticalHit(987654321, 272, .4, counter: true, fx: fx),
              ],
            ),
          ),
        ),
      );
      expect(find.textContaining('破阵 · 暴击 272%'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
}
