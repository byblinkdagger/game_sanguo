import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/app/campaign.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('old inventory survives migration and new save', () {
    final data = jsonDecode(Game().save(3)) as Map;
    data.remove('build');
    data['levels'] = [3, 2, 0, 0, 0, 0, 0, 0, 0];
    data['gear'] = [1, 3, 7, 8];
    final g = SaveCodec.decode(jsonEncode(data), 3);
    expect(g.levels.length, 18);
    expect(g.gear, data['gear']);
    expect(SaveCodec.decode(g.save(3), 3).gear, g.gear);
  });
  test('set thresholds, swap, reforge and persistence', () {
    final g = Game(5);
    final b = g.build;
    for (int i = 0; i < 4; i++) {
      b.loot(i, 10, g.random);
      b.traits[i] = 1;
      if (i == 1) expect(b.stat(0), 15);
    }
    expect(b.stat(0), 40);
    b.loot(4, 12, g.random);
    b.equip(4);
    expect(b.count(0), 3);
    final old = b.traits[4];
    g.reforge(4);
    expect(b.traits[4], (old + 1) % 4);
    expect(SaveCodec.decode(g.save(0), 0).build.worn, b.worn);
  });
  test('skill budget and cooldown', () {
    final g = Game()..stage = 20;
    g.build
      ..learn(5, 0)
      ..learn(3, 0)
      ..learn(4, 0)
      ..learn(5, 0);
    expect(g.build.learned, {3, 4});
    g.toggleAuto();
    g.tick();
    g.toggleAuto();
    g.toggleAuto();
    expect(g.sequence, 1);
    expect(g.build.cooldown, 5);
    g.build.auto = true;
    g.catchUp(5);
    expect(g.special, isTrue);
  });
  testWidgets('cast, learn, reset, enter and exit dark screen', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      Campaign(LocalStore(await SharedPreferences.getInstance())),
    );
    await t.tap(find.text('自动战法 · 关'));
    await t.pump();
    expect(find.text('自动战法 · 开'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('8s'), findsOneWidget);
    await t.tap(find.text('天赋'));
    await t.pump();
    await t.tap(find.textContaining('强攻'));
    await t.pump();
    expect(find.textContaining('余 1 点'), findsOneWidget);
    await t.tap(find.text('免费重置'));
    await t.pump();
    expect(find.textContaining('余 2 点'), findsOneWidget);
    await t.tap(find.byIcon(Icons.settings));
    await t.pump();
    await t.tap(find.text('进入暗屏'));
    await t.pump();
    expect(find.textContaining('双击恢复'), findsOneWidget);
    await t.tapAt(const Offset(250, 250));
    await t.pump(const Duration(milliseconds: 80));
    await t.tapAt(const Offset(250, 250));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('天赋'), findsOneWidget);
  });

  testWidgets('PiP callback keeps the inactive battle running', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      Campaign(LocalStore(await SharedPreferences.getInstance())),
    );
    Future<void> pip(bool on) async {
      await t.binding.defaultBinaryMessenger.handlePlatformMessage(
        'sanguo/window',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('pipChanged', on),
        ),
        (_) {},
      );
      await t.pump();
    }

    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await pip(true);
    expect(find.text('武将'), findsNothing);
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('33 / 45'), findsOneWidget);
    await pip(false);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(find.text('武将'), findsOneWidget);
  });
}
