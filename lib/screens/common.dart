import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/entry.dart';
import '../providers/book.dart';

export 'package:flutter/material.dart';
export 'package:provider/provider.dart';

export '../models/entry.dart';
export '../providers/book.dart';

const teal = Color(0xff0D9488),
    green = Color(0xff137854),
    red = Color(0xffc64c34),
    ink = Color(0xff123833);
const gap = SizedBox(height: 16);
const heading = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w700,
  color: ink,
);
const icons = [
  Icons.restaurant,
  Icons.directions_bus,
  Icons.shopping_bag_outlined,
  Icons.bolt,
  Icons.spa_outlined,
  Icons.favorite_outline,
  Icons.school_outlined,
  Icons.movie_outlined,
  Icons.category_outlined,
];
void toast(BuildContext c, String s) {
  ScaffoldMessenger.of(c)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));
}

Widget panel(Widget child, {Color color = Colors.white}) => Container(
  width: double.infinity,
  margin: const EdgeInsets.only(bottom: 12),
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Color(0x09123833), blurRadius: 14, offset: Offset(0, 4)),
    ],
  ),
  child: child,
);
Widget empty(String message) => panel(
  Column(
    children: [
      gap,
      const CircleAvatar(
        radius: 32,
        backgroundColor: Color(0xffdef5ef),
        child: Icon(Icons.receipt_long_outlined, color: teal, size: 32),
      ),
      gap,
      Text(message, textAlign: TextAlign.center),
      gap,
    ],
  ),
);
Widget stack(List<Widget> children) =>
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
Widget amount(int n, Color color, {double size = 18}) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(
    rs(n),
    style: TextStyle(fontSize: size, fontWeight: FontWeight.bold, color: color),
  ),
);
Widget choice<T>(
  List<T> values,
  T current,
  String Function(T) name,
  ValueChanged<T> change,
) => Container(
  padding: const EdgeInsets.all(4),
  decoration: BoxDecoration(
    color: const Color(0xffe3efed),
    borderRadius: BorderRadius.circular(15),
  ),
  child: Row(
    children: [
      for (final v in values)
        Expanded(
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: v == current ? Colors.white : null,
              foregroundColor: v == current ? ink : Colors.blueGrey.shade700,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => change(v),
            child: Text(name(v), textAlign: TextAlign.center),
          ),
        ),
    ],
  ),
);
Widget transaction(
  BuildContext c,
  Entry e,
  ValueChanged<Entry> edit, {
  bool actions = false,
}) {
  final color = e.income ? green : red;
  return panel(
    stack([
      Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withAlpha(22),
            foregroundColor: color,
            child: Icon(
              e.income ? Icons.south_west : icons[expenses.indexOf(e.category)],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: stack([
              Text(
                e.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(e.category),
              if (!actions)
                Text(
                  pretty(e.date),
                  style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
            ]),
          ),
          const SizedBox(width: 6),
          Flexible(child: amount(e.income ? e.amount : -e.amount, color)),
        ],
      ),
      if (actions)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              tooltip: 'Edit',
              onPressed: () => edit(e),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete',
              color: red,
              onPressed: () async {
                final yes = await showDialog<bool>(
                  context: c,
                  builder: (d) => AlertDialog(
                    title: const Text('Delete transaction?'),
                    content: Text(
                      '${e.title} • ${rs(e.amount)}\nThis cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(d),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(d, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (yes == true && c.mounted) {
                  final ok = await c.read<Book>().write(e, delete: true);
                  if (c.mounted)
                    toast(c, ok ? 'Transaction deleted' : 'Could not delete');
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
    ]),
  );
}
