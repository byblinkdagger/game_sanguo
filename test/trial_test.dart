import 'package:sanguo/ui/panels/vault.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/game.dart';
import 'package:sanguo/infrastructure/save_codec.dart';
import 'package:sanguo/ui/panels/draft.dart';
import 'package:sanguo/ui/battle/field.dart';
import 'package:sanguo/ui/landscape.dart';
import 'package:sanguo/world/treasures.dart';

void main() {
  test('queued burst survives reload and consumes exactly one full meter', () {
    final g = Game(1)..stage = 8;
    g.vault.reward(g.random, progress: 1, guaranteed: true);
    expect(g.vault.ready, true);
    g.vault.unleash();
    g.vault.unleash();
    final h = SaveCodec.decode(g.save(0), 0);
    h.tick();
    expect(h.hit, 12 + 12 * 360 ~/ 100);
    expect(h.vault.energy, 0);
    expect(h.vault.unleashed, true);
    h.catchUp(12);
    expect(h.vault.ready, true);
  });
  testWidgets('narrow formation and relic drops fit the portrait viewport', (
    tester,
  ) async {
    final g = Game(8);
    g.tower.begin(g.random);
    g.tower.streak = 1;
    g.vault.reward(g.random, progress: 1, guaranteed: true);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 290,
              child: Column(
                children: [
                  TrialDraft(g, (fn) => fn(), narrow: true),
                  VaultPanel(g, (fn) => fn()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 420));
    expect(tester.takeException(), isNull);
  });

  test('old saves, first boss, pity and unique relic tiers', () {
    final old = jsonDecode(Game().save(0)) as Map;
    old.remove('vault');
    old['tower'] = {'active': false, 'damage': 0, 'elapsed': 0, 'cleared': 0};
    final g = SaveCodec.decode(jsonEncode(old), 0)..wave = 4;
    g.levels[0] = 300;
    g.tick();
    final v = g.vault;
    expect(v.active, 0);
    expect(v.glow, 3);
    expect(v.unread, {0});
    for (var i = 1; i < 12; i++) {
      v.dry = 17;
      v.reward(g.random, progress: 1, guaranteed: false);
      expect(v.ranks.reduce((a, b) => a + b), i + 1);
      if (i == 3) expect(v.found, 4);
    }
    expect(v.complete, true);
    v.reward(g.random, progress: 1, guaranteed: true);
    expect(v.frenzy, 30);
    v.equip(2);
    final h = SaveCodec.decode(g.save(100), 100);
    expect(h.vault.active, 2);
    expect(h.vault.unread, {0, 1, 3});
    expect(h.vault.frenzy, 30);
  });
  test('relic triggers require matching attack', () {
    final v = Game().vault;
    int proc({bool skill = false, bool hero = false, bool crit = false}) =>
        v.trigger(hit: 300, power: 100, skill: skill, hero: hero, crit: crit);
    for (final r in Relic.values) {
      v.ranks[r.index] = 1;
      v.equip(r.index);
      expect(proc(), 0);
      switch (r) {
        case Relic.seal:
          for (int i = 0; i < 3; i++) {
            expect(proc(), 0);
          }
          expect(proc(), 180);
        case Relic.scroll:
          expect(proc(hero: true), 120);
        case Relic.mirror:
          expect(proc(crit: true), 150);
        case Relic.fan:
          expect(proc(skill: true), 300);
      }
      expect(v.proc, r);
    }
  });
  test('farm rewards after 40 kills, offline progress persists', () {
    final g = Game()..farm = true;
    g.levels[0] = 100;
    g.catchUp(39);
    expect(g.vault.active, -1);
    final h = SaveCodec.decode(g.save(1), 2);
    expect(h.vault.found, 1);
    expect(h.summary, contains('奇珍'));
  });
  test(
    'draft is persistent and paused, counter, rolling cards, elite and withdrawal',
    () {
      final g = Game(9)..damage = 7;
      g.tower.begin(g.random);
      final h = SaveCodec.decode(g.save(0), 500);
      final t = h.tower;
      expect(t.offers, g.tower.offers);
      expect(t.offers.toSet().length, 3);
      expect(t.elapsed, 0);
      expect(t.hp, greaterThan(t.baseHp));
      t.pick(t.offers.first);
      t.elapsed = 3;
      t.intercept();
      final restart = SaveCodec.decode(h.save(50), 50);
      restart.tick();
      expect(restart.tower.broke, true);
      expect(restart.tower.counter, false);
      h.levels[0] = 999;
      final drawn = [t.tactics.first];
      for (int i = 0; i < 5; i++) {
        if (i > 0) {
          drawn.add(t.offers.first);
          t.pick(t.offers.first);
        }
        h.tick();
        expect(t.drafting, true);
        expect(t.best, i + 1);
        expect(t.streak, i + 1);
      }
      expect(t.tactics, drawn.skip(2));
      expect(h.vault.found, greaterThanOrEqualTo(2));
      expect(h.build.quality, contains(greaterThanOrEqualTo(4)));
      h.toggleTower();
      expect(t.tactics, isEmpty);
      expect(h.damage, 7);
      expect(t.best, 5);
      expect(t.floor, 6);
    },
  );
  test('trial failure resets tactics and leaves campaign untouched', () {
    final g = Game()..wave = 2;
    final t = g.tower..cleared = 20;
    t.begin(g.random);
    t.pick(t.offers.first);
    final limit = t.limit;
    g.catchUp(limit);
    expect(t.active, false);
    expect(t.report, contains('差'));
    expect(g.wave, 2);
    expect(t.tactics, isEmpty);
    expect(t.cleared, 20);
  });
  testWidgets('trial, interactive counter, relic drop and journal', (
    tester,
  ) async {
    final g = Game(4);
    late StateSetter update;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, set) {
              update = set;
              return Landscape(g, set, () {});
            },
          ),
        ),
      ),
    );
    Future<void> tap(String text) async {
      await tester.tap(find.textContaining(text).first);
      await tester.pump();
    }

    await tap('无尽塔');
    await tester.tap(find.text('奇阵试炼'));
    await tester.pump();
    expect(find.byType(TrialDraft), findsOneWidget);
    await tap('长蛇');
    await tap(g.tower.offers.first.name);
    expect(find.byType(Battlefield), findsOneWidget);
    update(() {
      g.catchUp(3);
    });
    await tester.pump();
    await tap('破阵！');
    expect(g.tower.counter, true);
    update(() {
      g.levels[0] = 999;
      g.tick();
    });
    await tester.pump();
    expect(find.byType(TrialDraft), findsOneWidget);
    await tester.tap(find.text('奇珍 !'));
    await tester.pump();
    await tap('佩戴中');
    expect(g.vault.unread, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
