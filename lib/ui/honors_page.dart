import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../world/title.dart';
import '../domain/game.dart';
import '../domain/honors.dart';
import 'shared/widgets.dart';

typedef SharePoster = Future<bool> Function(Uint8List);

class HonorsPage extends StatelessWidget {
  final Game game;
  final SharePoster? share;
  const HonorsPage(this.game, {super.key, this.share});
  @override
  Widget build(BuildContext context) {
    final all = game.honors;
    return Scaffold(
      backgroundColor: ink,
      appBar: AppBar(
        backgroundColor: panel,
        foregroundColor: amber,
        title: label('特殊成就   ${game.earnedCount} / ${all.length}', 19, amber),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(10),
              children: [
                for (final h in all)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: panel,
                      border: Border(
                        left: BorderSide(
                          color: h.earned ? amber : Colors.white24,
                          width: 4,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        sprite('trophy', 30, h.earned ? amber : Colors.white30),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              label(h.name, 16, h.earned ? amber : cream),
                              label(
                                h.progress,
                                12,
                                h.earned ? mint : Colors.white70,
                              ),
                              if (!h.earned)
                                LinearProgressIndicator(
                                  value: h.current / h.target,
                                  color: mint,
                                  backgroundColor: ink,
                                  minHeight: 3,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        button(
                          h.earned ? '分享' : '未达成',
                          h.earned
                              ? () => showDialog<void>(
                                  context: context,
                                  builder: (_) =>
                                      _Poster(game.cardFor(h)!, share),
                                )
                              : null,
                          active: h.earned,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatefulWidget {
  final HonorCard card;
  final SharePoster? share;
  const _Poster(this.card, this.share);
  @override
  State<_Poster> createState() => _PosterState();
}

class _PosterState extends State<_Poster> {
  final key = GlobalKey();
  bool busy = false;
  String status = '';
  Future<void> send(bool picture) async {
    if (busy) return;
    setState(() {
      busy = true;
      status = '';
    });
    var result = '分享失败，请尝试复制文案';
    try {
      if (picture) {
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          if (data != null &&
              await widget.share!(Uint8List.sublistView(data))) {
            result = '';
          }
        } finally {
          image.dispose();
        }
      } else {
        await Clipboard.setData(ClipboardData(text: widget.card.text));
        result = '战报已复制，去微信粘贴吧';
      }
    } on Exception {
      result = picture ? '分享失败，请尝试复制文案' : '剪贴板不可用，可截屏保存战报';
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          status = result;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    return Dialog(
      backgroundColor: ink,
      insetPadding: const EdgeInsets.all(10),
      child: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RepaintBoundary(
                key: key,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ink,
                    border: Border.all(color: amber, width: 3),
                    image: const DecorationImage(
                      image: AssetImage('assets/pass.png'),
                      alignment: Alignment.center,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.none,
                      opacity: .40,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      label('$gameTitle   ◆   成 就 战 报', 13, cream),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          sprite('trophy', 27, amber),
                          const SizedBox(width: 8),
                          label(c.honor.name, 26, amber),
                        ],
                      ),
                      label('${c.honor.goal} · ${c.honor.current}', 15, mint),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final i in c.team) sprite('u${portrait(i)}', 64),
                        ],
                      ),
                      label('当前阵容 · ${c.lineup}', 14),
                      const SizedBox(height: 6),
                      FittedBox(
                        child: ColoredBox(
                          color: ink,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: label(
                              '无尽塔 ${c.floor} 层   ·   击退 ${c.kills} 人   ·   成就 ${c.unlocked}/${c.total}',
                              13,
                              amber,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (status.isNotEmpty) label(status, 13, mint),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                children: [
                  button('复制文案', busy ? null : () => send(false)),
                  if (widget.share != null)
                    button(
                      '分享图片',
                      busy ? null : () => send(true),
                      active: true,
                    ),
                  button('关闭', () => Navigator.pop(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
