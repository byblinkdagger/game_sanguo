import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/launch.dart';
import 'infrastructure/game_window.dart';
import 'infrastructure/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    GameBoot(() async {
      final store = LocalStore(await SharedPreferences.getInstance());
      await GameWindow.orient(store.portraitMode);
      if (!GameWindow.windows) {
        await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      }
      return store;
    }),
  );
}
