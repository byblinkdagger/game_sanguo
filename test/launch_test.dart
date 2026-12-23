import 'package:sanguo/app/campaign.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanguo/app/launch.dart';
import 'package:sanguo/infrastructure/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('启动完成可直接进入，静音默认生效，设置即时试听并记住', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final store = LocalStore(await SharedPreferences.getInstance());
    final calls = <String>[];
    const channel = MethodChannel('sanguo/window');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'cue') calls.add(call.arguments as String);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await t.pumpWidget(const MaterialApp(home: SizedBox()));
    final ctx = t.element(find.byType(MaterialApp));
    await t.runAsync(() async {
      for (final name in ['dusk', 'field0', 'u0', 'u9', 'crown']) {
        await precacheImage(AssetImage('assets/$name.png'), ctx);
      }
    });
    await t.pumpWidget(GameBoot(() async => store));
    expect(find.text('三国摸鱼传'), findsOneWidget);
    await t.pump();
    await t.pump();
    await t.tap(find.text('轻触进入战场'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(calls, isEmpty);
    await t.tap(find.byTooltip('设置'));
    await t.pump();
    await t.tap(find.text('音效 · 关'));
    await t.pump();
    expect(calls, ['skill']);
    expect(
      store.restore(DateTime.now().millisecondsSinceEpoch ~/ 1000).sound,
      true,
    );
    await t.tap(find.text('音效 · 开'));
    await t.pump();
    expect(calls.last, 'stop');
    await t.pump(const Duration(seconds: 2));
    expect(find.text('音效 · 关'), findsOneWidget);
    await t.tap(find.text('音效 · 关'));
    await t.pumpWidget(const SizedBox());
    calls.clear();
    await t.pumpWidget(Campaign(store));
    expect(calls, isEmpty);
    await t.pump(const Duration(seconds: 1));
    expect(calls, hasLength(1));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(calls.last, 'stop');
    await t.pump(const Duration(seconds: 2));
    expect(calls, hasLength(2));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });
}
