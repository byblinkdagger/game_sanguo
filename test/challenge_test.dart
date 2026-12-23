import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/domain/challenge.dart';
import 'package:sanguo/world/generals.dart';
import 'package:sanguo/ui/challenge_page.dart';

void main() {
  final match = FriendChallenge(184203);
  test('SG1 accepts a single code or complete message and detects typos', () {
    expect(match.code, 'SG1-184203-00');
    expect(match.pool, [8, 10, 9, 7, 6, 2]);
    expect(match.enemy, 4);
    expect(match.health, 8000);
    expect(FriendChallenge.parse(match.invitation())!.pool, match.pool);
    expect(FriendChallenge.parse(match.code.toLowerCase())!.enemy, match.enemy);
    for (final bad in [
      '',
      'SG2-184203-00',
      'SG1-184204-00',
      '${match.code}9',
      '${match.code} ${match.code}',
    ]) {
      expect(FriendChallenge.parse(bad), isNull);
    }
    expect(
      () => ChallengeBattle(match, [...match.pool.take(2), match.enemy]),
      throwsArgumentError,
    );
    expect(
      () => ChallengeBattle(match, List.filled(3, match.pool.first)),
      throwsArgumentError,
    );
  });
  test(
    'seeded teams can win without campaign progression, replay has identical score',
    () {
      for (int seed = 0; seed < 1000000; seed += 9973) {
        final c = FriendChallenge(seed);
        expect(c.pool.toSet(), hasLength(6));
        expect(c.pool, isNot(contains(c.enemy)));
        final bond = bonds.firstWhere((b) => b.$2.every(c.pool.contains));
        final picks = {...bond.$2, ...c.pool}.take(3).toList();
        final game = ChallengeBattle(c, picks);
        final replay = ChallengeBattle(
          FriendChallenge.parse(c.invitation())!,
          picks,
        );
        for (int t = 0; t < 40; t++) {
          game.tick();
          replay.tick();
        }
        expect(game.defeated, isTrue, reason: c.code);
        expect(game.elapsed, lessThanOrEqualTo(30));
        expect(game.kills, 0);
        expect(game.gold, 300);
        expect(game.share, replay.share);
        expect(FriendChallenge.parse(game.share)!.code, c.code);
      }
    },
  );
  test('timeout leaves final state available for sharing', () {
    final game = ChallengeBattle(match, match.pool.take(3).toList())
      ..elapsed = 29;
    game.tick();
    game.tick();
    expect(game.elapsed, 30);
    expect(game.share, contains('还差'));
  });
  testWidgets('paste invitation, deploy, copy result, replay and exit', (
    t,
  ) async {
    t.view.physicalSize = const Size(800, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    var clipboard = match.invitation();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.getData') return {'text': clipboard};
        if (call.method == 'Clipboard.setData') {
          clipboard = call.arguments['text'];
        }
        return null;
      },
    );
    await t.pumpWidget(const MaterialApp(home: ChallengePage()));
    Future<void> tap(String name) async {
      await t.tap(find.text(name));
      await t.pump();
    }

    await tap('粘贴导入');
    await t.pump();
    expect(find.text(match.code), findsOneWidget);
    for (final i in match.pool.take(3)) {
      await tap(heroes[i]);
    }
    await tap('开始挑战（3/3）');
    await t.pump(const Duration(seconds: 31));
    await tap('复制战绩');
    expect(clipboard, contains('我用'));
    expect(FriendChallenge.parse(clipboard)!.code, match.code);
    await tap('再战');
    expect(find.textContaining('剩余 30 秒'), findsOneWidget);
    t.view.physicalSize = const Size(360, 760);
    await t.pump();
    await t.pumpWidget(const SizedBox());
  });
}
