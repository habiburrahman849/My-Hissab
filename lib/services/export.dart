import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/entry.dart';

String csvText(List<Entry> rows) {
  // Quoting CSV alone does not stop Excel from evaluating formulas.
  String safe(String s) => RegExp(r'^[\s]*[=+@-]').hasMatch(s) ? "'$s" : s;
  return '\uFEFF' +
      const ListToCsvConverter().convert([
        ['Date', 'Type', 'Title', 'Category', 'Amount'],
        for (final e in rows)
          [
            iso(e.date),
            e.income ? 'Income' : 'Expense',
            safe(e.title),
            e.category,
            decimal(e.amount),
          ],
      ]);
}

Future<void> exportAll(List<Entry> rows) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/My-Hissab.csv');
  await file.writeAsString(csvText(rows), flush: true);
  await Share.shareXFiles([
    XFile(file.path, mimeType: 'text/csv'),
  ], subject: 'My Hissab • PKR');
}
