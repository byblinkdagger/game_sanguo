import 'package:sanguo/application/game_session.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/domain/game.dart';

// Keep the seeded engine for consistent combat rolls across screenshot runs.
class _PreviewStore implements GameStore {
  final Game game;
  @override
  final bool portraitMode;
  _PreviewStore(this.game, {this.portraitMode = false});
  @override
  Game restore(int timestamp) => game..catchUp(0);
  @override
  Future<bool> write(Game game, int timestamp) async => true;
  @override
  Future<bool> setPortrait(bool value) async => true;
}

void main() {
  testWidgets('capture', (t) async {
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    final g = Game(4)
      ..train(1)
      ..train(2)
      ..wave = 4;
    for (int i = 0; i < 16; i++) {
      g.build.loot(i, 4 + i, g.random, grade: 4 - i ~/ 4);
    }
    g.stage = 12;
    g.mount = 4;
    g.lead(1);
    g.gold = 7200;
    g.charge = 3;
    g.toggleAuto();
    g.ranks[1] = 2;
    g.build.dust = 328;
    g.tower.cleared = 9;
    g.build.learn(0, 0);
    await t.runAsync(() async {
      final loader = FontLoader('Roboto')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              File(
                '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
              ).readAsBytesSync(),
            ),
          ),
        );
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    });
    await t.pumpWidget(Campaign(_PreviewStore(g)));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await t.runAsync(() async {
      for (int frame = 0; frame < 4; frame++) {
        await precacheImage(
          AssetImage('assets/ride4_$frame.png'),
          t.element(find.byType(Scaffold)),
        );
      }
    });
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    await t.pump(const Duration(milliseconds: 430));
    await expectLater(
      find.byType(Campaign),
      matchesGoldenFile('../docs/screenshots/preview.png'),
    );
    await t.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/arm1.png'),
        t.element(find.byType(Scaffold)),
      );
    });
    await t.tap(find.text('武将'));
    await t.pump();
    await t.tap(find.textContaining('青龙偃月  Lv.'));
    await t.pump();
    await expectLater(
      find.byType(Campaign),
      matchesGoldenFile('../docs/screenshots/roster.png'),
    );
    for (final tab in ['天赋', '军械', '无尽塔']) {
      if (tab == '无尽塔') {
        await t.runAsync(() async {
          await precacheImage(
            const AssetImage('assets/tower.png'),
            t.element(find.byType(Scaffold)),
          );
        });
      }
      await t.tap(find.text(tab));
      await t.pump();
      await expectLater(
        find.byType(Campaign),
        matchesGoldenFile(
          tab == '无尽塔'
              ? '../docs/screenshots/tower.png'
              : tab == '天赋'
              ? '../docs/screenshots/talents.png'
              : '../docs/screenshots/equipment.png',
        ),
      );
    }
    for (int m = 1; m <= 4; m++) {
      final sample = Game(m)
        ..stage = 16
        ..mount = m
        ..charge = 1
        ..team = [
          [3, 7, 16, 1][m - 1],
          0,
          2,
        ];
      sample.levels[sample.team.first] = 8;
      sample.levels[2] = 3;
      await t.pumpWidget(Campaign(_PreviewStore(sample), key: ValueKey(m)));
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 180));
        await precacheImage(
          AssetImage('assets/ride${m}_1.png'),
          t.element(find.byType(Scaffold)),
        );
      });
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 420));
      await expectLater(
        find.byType(Campaign),
        matchesGoldenFile('../docs/screenshots/mounted$m.png'),
      );
    }
    for (final scene in ['river', 'portrait', 'elite']) {
      final sample = Game(42)
        ..train(1)
        ..train(2)
        ..stage = 8
        ..wave = 4
        ..mount = 4
        ..charge = 1;
      sample.lead(1);
      sample.charge = 3;
      sample.toggleAuto();
      if (scene == 'river') {
        sample.team = [7, 8, 14];
      }
      if (scene == 'elite') {
        sample.team = [8, 17, 2];
      }
      for (final id in sample.team) {
        sample.levels[id] = 1;
      }
      sample.tower.cleared = 9;
      if (scene == 'elite') sample.toggleTower();
      sample.build.loot(0, 16, sample.random, grade: 3);
      sample.build.history.addAll([
        '主线 9   史诗 · 青龙战刃 → 攻击 +26',
        '主线 8   精良 · 白虎战甲 → 攻击 +17',
      ]);
      sample.kills = 136;
      sample.gold = 1250;
      sample.build.dust = 26;
      final vertical = scene == 'portrait';
      t.view.physicalSize = vertical
          ? const Size(390, 844)
          : const Size(800, 360);
      await t.pumpWidget(
        Campaign(
          _PreviewStore(sample, portraitMode: vertical),
          key: ValueKey(scene),
        ),
      );
      await t.runAsync(() async {
        await precacheImage(
          AssetImage(
            scene == 'elite' ? 'assets/tower.png' : 'assets/river.png',
          ),
          t.element(find.byType(Scaffold)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 240));
      });
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 470));
      await expectLater(
        find.byType(Campaign),
        matchesGoldenFile('../docs/screenshots/$scene.png'),
      );
    }
    t.view.physicalSize = const Size(800, 360);
    await t.pumpWidget(
      Campaign(_PreviewStore(Game(7)), key: const ValueKey('challenge')),
    );
    await t.pump();
    await t.tap(find.text('好友挑战'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.enterText(find.byType(TextField), 'SG1-184203-00');
    await t.tap(find.text('导入'));
    await t.pump();
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    });
    await t.pump(const Duration(milliseconds: 500));
    await expectLater(
      find.byType(Campaign),
      matchesGoldenFile('../docs/screenshots/challenge.png'),
    );
    final trial = Game(13)
      ..train(1)
      ..train(2)
      ..wave = 4
      ..mount = 3;
    trial.levels[0] = 8;
    trial.tower.cleared = 9;
    await t.pumpWidget(
      Campaign(_PreviewStore(trial), key: const ValueKey('trial')),
    );
    Future<void> snap(String scene) async {
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 240));
      });
      await t.pump(const Duration(milliseconds: 450));
      await expectLater(
        find.byType(Campaign),
        matchesGoldenFile('../docs/screenshots/$scene.png'),
      );
    }

    await t.pump(const Duration(seconds: 1));
    await snap('treasure');
    await t.tap(find.text('奇珍 !'));
    await t.pump();
    await snap('vault');
    await t.tap(find.text('无尽塔'));
    await t.pump();
    await t.tap(find.text('奇阵试炼'));
    await t.pump();
    await snap('draft');
    await t.tap(find.textContaining(trial.tower.offers.first.name).first);
    await t.pump();
    await t.pump(const Duration(seconds: 3));
    await snap('trial');
  });
}
