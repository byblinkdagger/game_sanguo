import '../shared/battle_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../domain/game.dart';
import '../shared/widgets.dart';

class SettingsPanel extends StatelessWidget {
  final Game g;
  final ValueChanged<VoidCallback> act;
  final VoidCallback mini, dim, rotate;
  final bool vertical;
  const SettingsPanel(
    this.g,
    this.act, {
    required this.mini,
    required this.dim,
    required this.rotate,
    required this.vertical,
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    final b = g.build;
    return ListView(
      children: [
        line(
          const Icon(Icons.screen_rotation, color: amber),
          '竖屏挂机',
          '记住方向，下次启动自动恢复。',
          [button(vertical ? '恢复横屏' : '切换竖屏', rotate, active: vertical)],
        ),
        if (defaultTargetPlatform == TargetPlatform.android)
          line(
            const Icon(Icons.picture_in_picture_alt, color: amber),
            '小屏挂机',
            'Android 8+ 画中画，需设备支持并允许使用。',
            [button('进入小屏', mini)],
          ),
        line(
          const Icon(Icons.dark_mode, color: amber),
          '暗屏挂机',
          '黑底精简显示，双击退出。Android 同时调暗并保持亮屏。',
          [button('进入暗屏', dim)],
        ),
        line(
          Icon(g.sound ? Icons.volume_up : Icons.volume_off, color: amber),
          '战斗音效',
          '普攻、暴击、战法与奇珍 · 后台和暗屏静音。',
          [
            button(g.sound ? '音效 · 开' : '音效 · 关', () {
              act(() => g.sound = !g.sound);
              BattleAudio.emit(context, g.sound ? 'skill' : 'stop');
            }, active: g.sound),
          ],
        ),
        line(sprite('sword', 32, amber), '自动战法', '每次就绪自动施放，多组羁绊轮换特效，离线生效。', [
          button(
            b.auto ? '已开启' : '已关闭',
            () => act(g.toggleAuto),
            active: b.auto,
          ),
        ]),
        line(sprite('flag', 32, amber), '战斗特效', '冲锋、火雨、刀光和掉落动画。', [
          button(
            b.fx ? '已开启' : '已关闭',
            () => act(() => b.fx = !b.fx),
            active: b.fx,
          ),
        ]),
      ],
    );
  }
}
