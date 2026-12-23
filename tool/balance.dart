import 'dart:io';
import 'package:sanguo/domain/game.dart';

void main() {
  for (final farm in [true, false]) {
    for (final seconds in [600, 3600, 28800]) {
      int gold = 0, iron = 0, kills = 0;
      for (int seed = 0; seed < 10; seed++) {
        final g = Game(seed)
          ..train(1)
          ..train(2)
          ..farm = farm;
        final start = g.gold;
        g.catchUp(seconds);
        while (g.kills >= g.goal) {
          g.claim();
        }
        gold += g.gold - start;
        iron += g.build.dust;
        kills += g.kills;
      }
      stdout.writeln(
        '${farm ? "farm" : "campaign"} ${seconds}s: ${gold ~/ 10} coins, ${iron ~/ 10} iron, ${kills ~/ 10} kills',
      );
    }
  }
}
