enum Section {
  story('战役', 'map'),
  team('武将', 'users'),
  gear('军械', 'sword'),
  bonds('羁绊', 'shield'),
  mounts('坐骑', 'flag'),
  missions('军令', 'trophy'),
  talents('天赋', 'crown'),
  vault('奇珍', 'crown'),
  tower('无尽塔', 'flag');

  final String title, icon;
  const Section(this.title, this.icon);
  static const tabs = [
    story,
    team,
    gear,
    bonds,
    mounts,
    missions,
    talents,
    vault,
  ];
}
