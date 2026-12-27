import 'package:flutter_test/flutter_test.dart';
import '../tool/check.dart' as checks;
import '../lib/services/export.dart';
import '../lib/models/entry.dart';

void main() {
  test('Periods, totals, categories and paisa', checks.main);
  test('CSV column order, Unicode, quotes and spreadsheet safety', () {
    final csv = csvText([
      Entry(
        'Lunch, "چائے"',
        'Food & Dining',
        false,
        DateTime(2026, 12, 22),
        1250,
      ),
      Entry('=1+2', 'Gift', true, DateTime(2026, 12, 21), 100),
    ]);
    expect(csv, startsWith('\uFEFFDate,Type,Title,Category,Amount'));
    expect(
      csv,
      contains('2026-12-22,Expense,"Lunch, ""چائے""",Food & Dining,12.50'),
    );
    expect(csv, contains("'=1+2"));
  });
}
