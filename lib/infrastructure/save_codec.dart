import 'dart:convert';
import '../domain/game.dart';
import '../world/treasures.dart';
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
    'plans': plans.map((p) => p.toList()).toList(),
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
    if (data['plans'] != null) {
      for (int i = 0; i < plans.length; i++) {
        plans[i].addAll(List<int>.from(data['plans'][i]));
      }
    }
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
    'trial': trial,
    'counter': counter,
    'drafting': drafting,
    'stance': stance.index,
    'offers': offers.map((e) => e.index).toList(),
    'tactics': tactics.map((e) => e.index).toList(),
    'streak': streak,
    'best': best,
    'report': report,
  };
  void load(Map data) {
    cleared = data['cleared'];
    elapsed = data['elapsed'];
    damage = data['damage'];
    active = data['active'];
    trial = active && data['trial'] == true;
    counter = trial && data['counter'] == true;
    drafting = trial && data['drafting'] == true;
    stance = Stance.values[data['stance'] ?? 0];
    for (final i in data['offers'] ?? []) {
      offers.add(Tactic.values[i]);
    }
    for (final i in data['tactics'] ?? []) {
      tactics.add(Tactic.values[i]);
    }
    streak = data['streak'] ?? 0;
    best = data['best'] ?? 0;
    report = data['report'] ?? '';
  }
}

extension GameSave on Game {
  String save(int now) => jsonEncode({
    'legacyKills': legacyKills,
    'sound': sound,
    'stable': ownedMount,
    'feed': feed,
    'horseRanks': horseRanks,
    'orderTiers': orderTiers,
    'bestCrit': bestCrit,
    'counterKills': counterKills,
    'ranks': ranks,
    'bondTurn': bondTurn,
    'rotation': [turn, charge, shout, charm, expeditions, coinFraction],
    'time': now,
    'summary': summary,
    'tower': tower.save(),
    'vault': {
      'ranks': vault.ranks,
      'energy': vault.energy,
      'armed': vault.armed,
      'active': vault.active,
      'dry': vault.dry,
      'strikes': vault.strikes,
      'unread': vault.unread.toList(),
      'frenzy': vault.frenzy,
      'farmKills': vault.farmKills,
    },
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
    g.bestCrit = map['bestCrit'] ?? 0;
    g.counterKills = map['counterKills'] ?? 0;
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
    g.stable = map['stable'] ?? g.mount;
    g.feed = map['feed'] ?? 0;
    g.sound = map['sound'] == true;
    if (map['horseRanks'] != null) {
      g.horseRanks.setAll(0, List<int>.from(map['horseRanks']));
    }
    if (map['orderTiers'] != null) {
      g.orderTiers.setAll(0, List<int>.from(map['orderTiers']));
    }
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
    final v = map['vault'];
    if (v != null) {
      g.vault.ranks.setAll(0, List<int>.from(v['ranks']));
      g.vault.energy = v['energy'] ?? 0;
      g.vault.armed = v['armed'] ?? false;
      g.vault.active = v['active'];
      g.vault.dry = v['dry'];
      g.vault.strikes = v['strikes'];
      g.vault.unread.addAll(List<int>.from(v['unread']));
      g.vault.farmKills = v['farmKills'] ?? 0;
      g.vault.frenzy = v['frenzy'] ?? 0;
    }
    g.catchUp(now - (map['time'] as int));
    return g;
  }
}
