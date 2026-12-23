import 'package:shared_preferences/shared_preferences.dart';
import '../application/game_session.dart';
import '../domain/game.dart';
import 'save_codec.dart';

class LocalStore implements GameStore {
  final SharedPreferences prefs;
  LocalStore(this.prefs);
  static const saveKey = 'campaign1';
  static const orientationKey = 'portraitIdle';
  @override
  Game restore(int timestamp) =>
      SaveCodec.decode(prefs.getString(saveKey), timestamp);
  @override
  Future<bool> write(Game game, int timestamp) =>
      prefs.setString(saveKey, game.save(timestamp));
  @override
  bool get portraitMode => prefs.getBool(orientationKey) ?? false;
  @override
  Future<bool> setPortrait(bool value) => prefs.setBool(orientationKey, value);
}
