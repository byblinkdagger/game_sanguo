import 'dart:async';
import 'package:flutter/foundation.dart';
import '../domain/game.dart';

abstract interface class GameStore {
  Game restore(int timestamp);
  Future<bool> write(Game game, int timestamp);
  bool get portraitMode;
  Future<bool> setPortrait(bool value);
}

int get now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

/// Owns one clock for all views, including PiP. A mode switch never resets it.
class GameSession extends ChangeNotifier {
  final GameStore store;
  final int Function() clock;
  late final Game game;
  late final Timer _timer;
  int? _pausedAt;
  GameSession(this.store, {int Function()? time})
    : clock = time ?? (() => now) {
    game = store.restore(clock());
    save();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_pausedAt != null) return;
      game.tick();
      notifyListeners();
      if (timer.tick % 5 == 0) save();
    });
  }
  void save() => unawaited(store.write(game, _pausedAt ?? clock()));
  void act(VoidCallback action) {
    action();
    notifyListeners();
    save();
  }

  void setRunning(bool running) {
    if (!running) {
      _pausedAt ??= clock();
      save();
    } else if (_pausedAt != null) {
      final seconds = clock() - _pausedAt!;
      _pausedAt = null;
      act(() => game.catchUp(seconds));
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    save();
    super.dispose();
  }
}
