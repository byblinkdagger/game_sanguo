import 'dart:async';
import 'package:flutter/material.dart';
import '../world/title.dart';
import '../application/game_session.dart';
import '../ui/launch_scene.dart';
import 'campaign.dart';

class GameBoot extends StatefulWidget {
  final Future<GameStore> Function() load;
  const GameBoot(this.load, {super.key});
  @override
  State<GameBoot> createState() => _GameBootState();
}

class _GameBootState extends State<GameBoot> {
  GameStore? store;
  bool entered = false, failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) prepare();
    });
  }

  Future<void> prepare() async {
    setState(() => failed = false);
    try {
      final gate = Future<void>.delayed(const Duration(milliseconds: 2200));
      final results = await Future.wait<Object?>([
        widget.load(),
        for (final name in ['dusk', 'field0', 'u0', 'u9', 'crown'])
          precacheImage(AssetImage('assets/$name.png'), context),
      ]);
      if (!mounted) return;
      setState(() => store = results.first as GameStore);
      await gate;
      if (mounted && !entered) enter();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  void enter() {
    if (store != null) setState(() => entered = true);
  }

  @override
  Widget build(BuildContext context) => entered
      ? Campaign(store!)
      : MaterialApp(
          title: gameTitle,
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: LaunchScene(
            ready: store != null,
            failed: failed,
            onTap: failed ? prepare : enter,
          ),
        );
}
