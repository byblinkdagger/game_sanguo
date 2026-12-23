import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/application/game_session.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:sanguo/ui/portrait_idle.dart';
import 'package:sanguo/ui/battle/scenery.dart';

void main() {
  testWidgets('portrait toggle retains one battle clock and survives restart', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(800, 360);
    SharedPreferences.setMockInitialValues({});
    final store = LocalStore(await SharedPreferences.getInstance());
    await t.pumpWidget(Campaign(store));
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('33 / 45'), findsOneWidget);
    await t.tap(find.byIcon(Icons.settings));
    await t.pump();
    await t.tap(find.text('切换竖屏'));
    t.view.physicalSize = const Size(360, 800);
    await t.pump();
    expect(store.portraitMode, true);
    expect(find.byType(PortraitIdle), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('21 / 45'), findsOneWidget);
    await t.tap(find.text('无尽塔'));
    await t.pump();
    expect(find.textContaining('第 1 层'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(Campaign(store));
    expect(find.byType(PortraitIdle), findsOneWidget);
    expect(find.text('回主线'), findsOneWidget);
    await t.tap(find.text('恢复横屏'));
    t.view.physicalSize = const Size(800, 360);
    await t.pump();
    expect(store.portraitMode, false);
    expect(find.byType(PortraitIdle), findsNothing);
    expect(find.text('回主线'), findsOneWidget);
  });
  testWidgets(
    'narrow portrait can select technique, cast and switch battle modes',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 640);
      final game = Game()
        ..train(1)
        ..train(2)
        ..stage = 8;
      SharedPreferences.setMockInitialValues({
        'portraitIdle': true,
        'campaign1': game.save(now + 5),
      });
      final prefs = await SharedPreferences.getInstance();
      await t.pumpWidget(Campaign(LocalStore(prefs)));
      await t.tap(find.text('关羽'));
      await t.pump();
      expect(SaveCodec.decode(prefs.getString('campaign1'), now).next, 1);
      await t.tap(find.text('自动战法 · 关'));
      await t.pump();
      expect(find.text('自动战法 · 开'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      expect(find.textContaining('8s'), findsOneWidget);
      await t.tap(find.text('去刷兵'));
      await t.pump();
      expect(find.text('去推图'), findsOneWidget);
      await t.tap(find.byIcon(Icons.settings));
      await t.pump();
      expect(find.text('竖屏挂机'), findsOneWidget);
    },
  );
  test('scenery follows terrain and tower milestones', () {
    final g = Game()..stage = 8;
    expect(Scenery.forGame(g).asset, 'river');
    g.stage = 12;
    expect(Scenery.forGame(g).weather, Weather.snow);
    g.toggleTower();
    expect(Scenery.forGame(g).weather, Weather.stars);
    g.tower.cleared = 4;
    expect(Scenery.forGame(g).weather, Weather.sparks);
  });
}
