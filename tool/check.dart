import '../lib/models/entry.dart';

void main() {
  void check(bool ok) {
    if (!ok) throw StateError('Check failed');
  }

  final sunday = DateTime(2027, 1, 3);
  final monday = DateTime(2026, 12, 28);
  check(start(sunday, Period.weekly) == monday);
  check(shift(sunday, Period.weekly, 1) == DateTime(2027, 1, 4));
  check(shift(DateTime(2024, 1, 31), Period.monthly, 1) == DateTime(2024, 2));
  check(parseAmount('12.50') == 1250 && parseAmount('0.01') == 1);
  for (final s in ['0', '-5', '1.333', 'NaN', '1e3', '']) {
    check(parseAmount(s) == null);
  }
  final rows = [
    Entry('Work', 'Salary', true, monday, 10000),
    Entry('Bus', 'Transport', false, sunday, 1250),
    Entry('Taxi', 'Transport', false, sunday, 300),
    Entry('Tea', 'Food & Dining', false, DateTime(2027, 1, 4), 100),
  ];
  final r = Report(rows, sunday, Period.weekly);
  check(
    r.net == 8450 &&
        r.expense == 1550 &&
        r.spending.length == 1 &&
        r.spending['Transport'] == 1550,
  );
  check(Report(rows, monday, Period.monthly).net == 10000);
  check(Report(rows, sunday, Period.daily).net == -1550);
  check(Report([], sunday, Period.daily).net == 0);
  check(Entry.read({...rows.first.row, 'id': 5}).id == 5);
  check(rs(-12345678) == 'Rs -123,456.78');
  print('All model checks passed.');
}
