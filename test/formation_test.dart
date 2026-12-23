import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/application/game_session.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:sanguo/world/generals.dart';
import 'package:sanguo/ui/battle/formations.dart';

void main() {
  test('toggle never adds a hit, auto respects cooldown and offline time', () {
    final g = Game(8)
      ..stage = 22
      ..toggleAuto()
      ..tick();
    expect(g.special, true);
    expect(g.lastBond, isNull);
    expect(g.build.cooldown, 8);
    g.toggleAuto();
    g.toggleAuto();
    expect(g.sequence, 1);
    g.catchUp(7);
    expect(g.special, false);
    final h = SaveCodec.decode(g.save(0), 1);
    expect(h.special, true);
    h.toggleAuto();
    h.catchUp(8);
    expect(h.build.cooldown, 0);
    expect(h.special, false);
  });
  test('bond rotation persists, legacy saves start with the first bond', () {
    final g = Game(2)
      ..team = [7, 8, 14]
      ..toggleAuto()
      ..tick();
    expect(g.lastBond?.$1, '苦肉计');
    expect(g.nextBond?.$1, '赤壁联军');
    expect(g.lastBond?.$4, isNot(g.nextBond?.$4));
    final h = SaveCodec.decode(g.save(0), 0);
    expect(h.nextBond, g.nextBond);
    final data = jsonDecode(g.save(0)) as Map;
    data.remove('bondTurn');
    expect(SaveCodec.decode(jsonEncode(data), 0).nextBond, g.lastBond);
  });
  test('late HP scales gradually and stays capped', () {
    final game = Game();
    for (int i = 0; i < 50; i++) {
      game.stage = i % 23;
      game.round = i ~/ 23;
      final base = 45 + 25 * i + 6 * i * i;
      game.wave = 0;
      expect(
        game.hp,
        i < 12 ? base : base * (100 + (i - 11).clamp(0, 11) * 2) ~/ 100,
      );
      game.wave = 4;
      expect(game.hp, base * 4 * (100 + (i - 11).clamp(0, 11) * 3) ~/ 100);
    }
    game.toggleTower();
    for (int i = 1; i <= 80; i++) {
      game.tower.cleared = i - 1;
      final base = (120 + 45 * i + 9 * i * i) * (i % 5 == 0 ? 3 : 2);
      final increase =
          (i - 2).clamp(0, 20) * 3 +
          (i - 22).clamp(0, 40) +
          (i % 5 == 0 ? 12 : 0);
      expect(game.hp, base * (100 + increase) ~/ 200);
    }
  });
  testWidgets('every bond draws its mapped effect', (t) async {
    final seen = <Formation>{};
    for (final bond in bonds) {
      final g = Game()
        ..team = List.of(bond.$2)
        ..stage = 16
        ..toggleAuto();
      for (final i in g.team) {
        g.levels[i] = 1;
      }
      SharedPreferences.setMockInitialValues({'campaign1': g.save(now + 5)});
      await t.pumpWidget(
        Campaign(
          LocalStore(await SharedPreferences.getInstance()),
          key: ValueKey(bond.$1),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 450));
      expect(
        find.textContaining('${bond.$1} · ${bond.$4.name}'),
        findsOneWidget,
      );
      final painter = t
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<FormationPainter>()
          .single;
      expect(painter.form, bond.$4);
      seen.add(painter.form);
    }
    expect(seen, Formation.values.toSet());
  });
  testWidgets('Windows keeps running while another window has focus', (
    t,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1120, 504);
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(
        Campaign(LocalStore(await SharedPreferences.getInstance())),
      );
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump(const Duration(seconds: 1));
      expect(find.textContaining('33 / 45'), findsOneWidget);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.tap(find.byIcon(Icons.settings));
      await t.pump();
      expect(find.text('进入小屏'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
