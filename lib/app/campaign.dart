import '../world/title.dart';
import '../ui/shared/battle_audio.dart';
import 'package:flutter/material.dart';
import '../application/game_session.dart';
import '../infrastructure/game_window.dart';
import '../ui/battle/field.dart';
import '../ui/landscape.dart';
import '../ui/honors_page.dart';
import '../ui/portrait_idle.dart';
import '../ui/panels/settings.dart';
import '../ui/shared/widgets.dart';

class Campaign extends StatefulWidget {
  final GameStore store;
  const Campaign(this.store, {super.key});
  @override
  State<Campaign> createState() => _CampaignState();
}

class _CampaignState extends State<Campaign> with WidgetsBindingObserver {
  late final GameSession session;
  late bool vertical;
  bool dark = false, pip = false, settings = false;
  final lastCue = Stopwatch();
  void play(String name) {
    if (name == 'stop') {
      lastCue.stop();
      GameWindow.cue(name);
      return;
    }
    if (!session.game.sound ||
        dark ||
        pip ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    if (lastCue.isRunning && lastCue.elapsedMilliseconds < 500) return;
    lastCue
      ..reset()
      ..start();
    GameWindow.cue(name);
  }

  final messenger = GlobalKey<ScaffoldMessengerState>();
  @override
  void initState() {
    super.initState();
    vertical = widget.store.portraitMode;
    session = GameSession(widget.store);
    WidgetsBinding.instance.addObserver(this);
    GameWindow.listen((enabled) {
      setState(() {
        pip = enabled;
        settings = false;
      });
      if (pip) session.setRunning(true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && lastCue.isRunning) play('stop');
    session.setRunning(
      state == AppLifecycleState.resumed ||
          ((pip || GameWindow.windows) && state == AppLifecycleState.inactive),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GameWindow.listen(null);
    if (lastCue.isRunning) play('stop');
    session.dispose();
    super.dispose();
  }

  void rotate() {
    setState(() {
      vertical = !vertical;
      settings = false;
    });
    widget.store.setPortrait(vertical);
    GameWindow.orient(vertical);
  }

  void dim(bool on) {
    setState(() {
      dark = on;
      settings = false;
    });
    if (on && lastCue.isRunning) play('stop');
    GameWindow.dim(on);
  }

  Future<void> mini() async {
    if (!await GameWindow.mini() && mounted) {
      messenger.currentState?.showSnackBar(
        const SnackBar(content: Text('画中画不可用，请检查设备支持与权限')),
      );
    }
  }

  void openSettings() => setState(() => settings = true);
  Widget view() {
    final g = session.game;
    if (dark) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () => dim(false),
        child: SizedBox.expand(
          child: Align(
            alignment: Alignment(0, ((now ~/ 30) % 5 - 2) * .28),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: label(
                '${g.location}    击退 ${g.kills}    ${g.gold} 铜    ·    双击恢复',
                15,
                Colors.white38,
              ),
            ),
          ),
        ),
      );
    }
    if (pip) {
      return Center(
        child: FittedBox(
          child: SizedBox(
            width: 800,
            height: 360,
            child: Column(
              children: [
                label(
                  '${g.location}    攻击 ${g.power}    ${g.gold} 铜',
                  30,
                  amber,
                ),
                Expanded(child: Battlefield(g, session.act, clean: true)),
              ],
            ),
          ),
        ),
      );
    }
    if (settings) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    label('设置', 19, amber),
                    const Spacer(),
                    button('返回战场 ×', () => setState(() => settings = false)),
                  ],
                ),
                Expanded(
                  child: SettingsPanel(
                    g,
                    session.act,
                    mini: mini,
                    dim: () => dim(true),
                    rotate: rotate,
                    vertical: vertical,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (vertical) {
      return PortraitIdle(
        g,
        session.act,
        rotate: rotate,
        dim: () => dim(true),
        settings: openSettings,
      );
    }
    return Landscape(g, session.act, openSettings);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: gameTitle,
    debugShowCheckedModeBanner: false,
    builder: (_, child) => BattleAudio(play: play, child: child!),
    scaffoldMessengerKey: messenger,
    theme: ThemeData.dark(),
    routes: {
      '/honors': (_) => ListenableBuilder(
        listenable: session,
        builder: (_, _) => HonorsPage(
          session.game,
          share: GameWindow.canShareImage ? GameWindow.shareImage : null,
        ),
      ),
    },
    home: Scaffold(
      backgroundColor: dark ? Colors.black : ink,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: session,
          builder: (_, _) => view(),
        ),
      ),
    ),
  );
}
