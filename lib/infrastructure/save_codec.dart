import 'dart:convert';
import '../domain/game.dart';
import '../domain/tower.dart';
import '../domain/builds.dart';

extension _BuildData on Builds {
  Map<String, dynamic> save() => {
    'quality': quality,
    'scraps': scraps,
    'dust': dust,
    'dry': dry,
    'history': history,
    'items': items,
    'traits': traits,
    'worn': worn,
    'skills': learned.toList(),
    'cd': cooldown,
    'auto': auto,
    'fx': fx,
  };
  void load(Map data) {
    if (data['quality'] != null) {
      quality.setAll(0, List<int>.from(data['quality']));
      dry = data['dry'];
      dust = data['dust'];
      scraps = data['scraps'] ?? 0;
      history.addAll(List<String>.from(data['history']));
    }
    items.setAll(0, List<int>.from(data['items']));
    traits.setAll(0, List<int>.from(data['traits']));
    worn.setAll(0, List<int>.from(data['worn']));
    learned.addAll(List<int>.from(data['skills']));
    cooldown = data['cd'];
    auto = data['auto'];
    fx = data['fx'];
  }
}

extension _TowerData on Tower {
  Map<String, dynamic> save() => {
    'cleared': cleared,
    'elapsed': elapsed,
    'damage': damage,
    'active': active,
  };
  void load(Map data) {
    cleared = data['cleared'];
    elapsed = data['elapsed'];
    damage = data['damage'];
    active = data['active'];
  }
}

extension GameSave on Game {
  String save(int now) => jsonEncode({
    'legacyKills': legacyKills,
    'ranks': ranks,
    'bondTurn': bondTurn,
    'rotation': [turn, charge, shout, charm, expeditions, coinFraction],
    'time': now,
    'summary': summary,
    'tower': tower.save(),
    'stats': [
      gold,
      stage,
      wave,
      campaignDamage,
      campaignElapsed,
      mount,
      kills,
      claims,
      round,
    ],
    'levels': levels,
    'team': team,
    'build': build.save(),
    'farm': farm,
  });
}

abstract final class SaveCodec {
  static Game decode(String? data, int now) {
    final g = Game();
    if (data == null) return g;
    final map = jsonDecode(data);
    g.bondTurn = map['bondTurn'] ?? 0;
    if (map['ranks'] != null) {
      g.ranks.setAll(0, List<int>.from(map['ranks']));
      final data = List<int>.from(map['rotation']);
      g.turn = data[0];
      g.charge = data[1];
      g.shout = data[2];
      g.charm = data[3];
      g.expeditions = data[4];
      g.coinFraction = data[5];
    }
    final s = List<int>.from(map['stats']);
    g.gold = s[0];
    g.stage = s[1];
    g.wave = s[2];
    g.damage = s[3];
    g.elapsed = s[4];
    g.mount = s[5];
    g.kills = s[6];
    g.claims = s[7];
    if (map['legacyKills'] == null) {
      g.legacyKills = g.claims * 20;
      g.claims = 0;
    } else {
      g.legacyKills = map['legacyKills'];
    }
    g.round = s[8];
    g.levels.setAll(0, List<int>.from(map['levels']));
    g.team = List<int>.from(map['team']);
    if (map['build'] != null) {
      g.build.load(map['build']);
    } else {
      for (int i = 0; i < 4; i++) {
        g.build.loot(i * 5, map['gear'][i], g.random);
      }
    }
    g.summary = map['summary'] ?? '';
    g.farm = map['farm'];
    if (map['tower'] != null) g.tower.load(map['tower']);
    g.catchUp(now - (map['time'] as int));
    return g;
  }
}
