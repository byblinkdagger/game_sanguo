import '../world/camp.dart';
import 'state.dart';

class Order {
  final OrderType type;
  final int tier, progress;
  const Order(this.type, this.tier, this.progress);
  bool get complete => tier >= type.targets.length;
  int get target => complete ? type.targets.last : type.targets[tier];
  bool get ready => !complete && progress >= target;
  int get copper => 80 * (tier + 1);
  int get iron => 1 + tier;
  int get feed => 2 + tier;
}

mixin Camp on GameState {
  Order orderFor(OrderType type) =>
      Order(type, orderTiers[type.index], switch (type) {
        OrderType.story => difficulty,
        OrderType.climb => tower.cleared,
        OrderType.damage => bestCrit,
        OrderType.heroes => levels.where((v) => v > 0).length,
      });
  int get readyOrders =>
      OrderType.values.where((type) => orderFor(type).ready).length;
  void collectOrder(OrderType type) {
    final o = orderFor(type);
    if (!o.ready) return;
    orderTiers[type.index]++;
    gold += o.copper;
    build.dust += o.iron;
    feed += o.feed;
    note = '${type.name}军令 · +${o.copper} 铜 · +${o.iron} 铁 · +${o.feed} 草料';
  }

  void switchMount(int i) {
    if (i < 0 || i > ownedMount) return;
    stable = ownedMount;
    mount = i;
  }

  int feedCost(int i) => 2 + horseRanks[i] * 2;
  int rideCost(int i) => 150 * (horseRanks[i] + 1) * (horseRanks[i] + 1);
  bool canDrill(int i) =>
      i > 0 &&
      i <= ownedMount &&
      horseRanks[i] < 5 &&
      feed >= feedCost(i) &&
      gold >= rideCost(i);
  void drill(int i) {
    if (!canDrill(i)) return;
    feed -= feedCost(i);
    gold -= rideCost(i);
    horseRanks[i]++;
  }
}
