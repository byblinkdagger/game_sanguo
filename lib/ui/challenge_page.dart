import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/challenge.dart';
import '../world/generals.dart';
import 'battle/field.dart';
import 'shared/widgets.dart';

void openChallenge(BuildContext context) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const ChallengePage()));
}

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});
  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  final input = TextEditingController();
  FriendChallenge match = FriendChallenge.generate();
  final picks = <int>[];
  ChallengeBattle? battle;
  Timer? timer;

  @override
  void dispose() {
    input.dispose();
    timer?.cancel();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  void load(FriendChallenge? value) {
    if (value == null) {
      message('挑战码无效，请复制一条完整的 SG1 挑战码');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      input.clear();
      match = value;
      picks.clear();
    });
  }

  Future<void> paste() async {
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (mounted && battle == null) {
        load(FriendChallenge.parse(data?.text ?? ''));
      }
    } on PlatformException {
      if (mounted) message('无法读取剪贴板，请手动输入');
    }
  }

  Future<void> copy() async {
    try {
      await Clipboard.setData(
        ClipboardData(text: battle?.share ?? match.invitation()),
      );
      if (mounted) message('已复制到剪贴板，去微信粘贴给好友吧');
    } on PlatformException {
      if (mounted) message('复制失败，请手动记录挑战码');
    }
  }

  void start() {
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final game = ChallengeBattle(match, picks);
    setState(() => battle = game);
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(game.tick);
      if (game.finished) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = battle;
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final narrow = box.maxWidth < 650;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: '退出挑战',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back, color: amber),
                          ),
                          label('好友挑战', 18, amber),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: label(match.code, 16, mint),
                            ),
                          ),
                        ],
                      ),
                      if (game == null) ...[
                        if (narrow) ...[
                          invite(),
                          const SizedBox(height: 12),
                          formation(),
                        ] else
                          Row(
                            children: [
                              Expanded(flex: 4, child: invite()),
                              const SizedBox(width: 16),
                              Expanded(flex: 5, child: formation()),
                            ],
                          ),
                      ] else
                        ...fight(game, narrow),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget invite() => Container(
    color: panel,
    padding: const EdgeInsets.all(12),
    child: Column(
      children: [
        Row(
          children: [
            sprite('u${portrait(match.enemy)}', 56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  label('守将 · ${heroes[match.enemy]}', 20, amber),
                  label('限时 30 秒   兵力 ${match.health}', 14),
                ],
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: button('复制邀请', copy, active: true)),
            const SizedBox(width: 6),
            button('换一题', () => load(FriendChallenge.generate())),
          ],
        ),
        TextField(
          controller: input,
          style: const TextStyle(color: cream, fontSize: 14),
          decoration: const InputDecoration(
            hintText: '输入挑战码或微信整段文案',
            hintStyle: TextStyle(color: Colors.white60),
          ),
          onSubmitted: (s) => load(FriendChallenge.parse(s)),
        ),
        Row(
          children: [
            Expanded(child: button('粘贴导入', paste)),
            const SizedBox(width: 6),
            button('导入', () => load(FriendChallenge.parse(input.text))),
          ],
        ),
        label('独立试炼 · 不消耗资源，原进度照常挂机', 12, mint),
      ],
    ),
  );

  Widget formation() {
    final hint = bonds.firstWhere((b) => b.$2.every(match.pool.contains));
    final links = bonds
        .where((b) => b.$2.every(picks.contains))
        .map((b) => b.$1)
        .join(' · ');
    return Column(
      children: [
        label('六选三 · 按点选顺序出战 · 统一 8 级骑的卢', 14, amber),
        for (int row = 0; row < 3; row++)
          Row(
            children: [
              for (final i in match.pool.skip(row * 2).take(2))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Material(
                      color: picks.contains(i)
                          ? const Color(0xff794436)
                          : panel,
                      child: InkWell(
                        onTap: () {
                          if (!picks.contains(i) && picks.length == 3) {
                            message('已选满三人，点已选武将可撤下');
                            return;
                          }
                          setState(() {
                            if (!picks.remove(i)) picks.add(i);
                          });
                        },
                        child: Row(
                          children: [
                            sprite('u${portrait(i)}', 48),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    label(heroes[i], 16, amber),
                                    label(generals[i].skill, 12),
                                  ],
                                ),
                              ),
                            ),
                            if (picks.contains(i))
                              label('${picks.indexOf(i) + 1}  ', 18, mint),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        label(
          links.isEmpty
              ? '可组${hint.$1} · ${hint.$2.map((i) => heroes[i]).join('、')}'
              : links,
          14,
          mint,
        ),
        SizedBox(
          width: double.infinity,
          child: button(
            '开始挑战（${picks.length}/3）',
            picks.length == 3 ? start : null,
            active: picks.length == 3,
          ),
        ),
      ],
    );
  }

  List<Widget> fight(ChallengeBattle g, bool narrow) => [
    FittedBox(
      child: label(
        '${heroes[match.enemy]}   ${(g.hp - g.damage).clamp(0, g.hp)} / ${g.hp}    ·    ${g.defeated
            ? "通关！用时 ${g.elapsed} 秒"
            : g.finished
            ? "挑战超时"
            : "剩余 ${FriendChallenge.seconds - g.elapsed} 秒"}',
        18,
        amber,
      ),
    ),
    LinearProgressIndicator(
      value: 1 - (g.damage / g.hp).clamp(0, 1),
      color: mint,
      backgroundColor: panel,
    ),
    SizedBox(
      width: double.infinity,
      height: narrow ? 170 : 185,
      child: FittedBox(
        child: SizedBox(
          width: 800,
          height: 245,
          child: Battlefield(
            g,
            (action) => setState(action),
            clean: true,
            portraitView: true,
            enemyPortrait: portrait(match.enemy),
          ),
        ),
      ),
    ),
    if (g.finished)
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          button('复制战绩', copy, active: true),
          button('再战', start),
          button('重新选将', () => setState(() => battle = null)),
        ],
      )
    else ...[
      label('点击指定下一次武将技 · ${g.charge} 秒后发动', 14, mint),
      Row(
        children: [
          for (final i in g.team)
            Expanded(
              child: button(
                '${heroes[i]} · ${generals[i].skill}',
                () => setState(() => g.order(i)),
                active: g.next == i,
              ),
            ),
        ],
      ),
    ],
  ];
}
