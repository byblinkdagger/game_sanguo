import 'package:flutter/material.dart';

int portrait(int i) => i < 9 ? i : i + 3;

const ink = Color(0xff1c182b),
    panel = Color(0xff30293e),
    amber = Color(0xffffcf77),
    cream = Color(0xffffebce),
    mint = Color(0xff87e6be);
Widget label(String s, [double size = 15, Color c = cream]) => Text(
  s,
  style: TextStyle(color: c, fontSize: size, fontWeight: FontWeight.bold),
);
Widget sprite(String name, double size, [Color? color]) => Image.asset(
  'assets/$name.png',
  width: size,
  height: size,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.none,
  color: color,
);
Widget button(
  String title,
  VoidCallback? action, {
  String? icon,
  bool active = false,
}) => TextButton(
  style: TextButton.styleFrom(
    backgroundColor: action == null
        ? ink
        : active
        ? const Color(0xff974432)
        : panel,
    foregroundColor: amber,
    disabledForegroundColor: Colors.white38,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: active ? amber : const Color(0xff645065)),
      borderRadius: BorderRadius.circular(4),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12),
  ),
  onPressed: action,
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          sprite(icon, 23, amber),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    ),
  ),
);

Widget line(
  Widget image,
  String title,
  String detail, [
  List<Widget> actions = const [],
]) => Container(
  margin: const EdgeInsets.only(bottom: 5),
  color: panel,
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  child: Row(
    children: [
      image,
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [label(title, 16, amber), label(detail, 13)],
        ),
      ),
      ...actions,
    ],
  ),
);
const rarityColors = [
  cream,
  mint,
  Color(0xff7ec8ff),
  Color(0xffd19aff),
  Color(0xffffb251),
  Color(0xffff7777),
];
