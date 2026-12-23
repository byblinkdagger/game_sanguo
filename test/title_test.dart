import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/world/title.dart';

void main() {
  test('各平台显示名称与游戏标题一致', () {
    String read(String path) => File(path).readAsStringSync();
    expect(
      read('android/app/src/main/AndroidManifest.xml'),
      contains('android:label="$gameTitle"'),
    );
    expect(
      read('ios/Runner/Info.plist'),
      contains(
        RegExp(
          '<key>CFBundleDisplayName</key>\\s*<string>${RegExp.escape(gameTitle)}</string>',
        ),
      ),
    );
    final title = gameTitle.codeUnits
        .map((unit) => '\\u${unit.toRadixString(16).padLeft(4, '0')}')
        .join();
    expect(
      read('windows/runner/main.cpp'),
      contains('window.Create(L"$title"'),
    );
    expect(
      read('windows/runner/Runner.rc'),
      contains('"ProductName", "$gameTitle"'),
    );
    expect(read('README.md').split('\n').first, contains(gameTitle));
  });
}
