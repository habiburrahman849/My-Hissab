enum Period { daily, weekly, monthly }

const expenses = [
  'Food & Dining',
  'Transport',
  'Shopping',
  'Bills & Utilities',
  'Personal Care',
  'Health',
  'Education',
  'Entertainment',
  'Other',
];
const earnings = ['Salary', 'Freelance', 'Business', 'Gift', 'Other'];
const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
String iso(DateTime d) => d.toIso8601String().split('T').first;
String pretty(DateTime d) => '${d.day} ${months[d.month - 1]} ${d.year}';
DateTime start(DateTime d, Period p) => DateTime(d.year, d.month, switch (p) {
  Period.daily => d.day,
  Period.weekly => d.day - d.weekday + 1,
  Period.monthly => 1,
});

/// Calendar arithmetic keeps weeks aligned even across month and year boundaries.
DateTime shift(DateTime d, Period p, int n) {
  final a = start(d, p);
  return p == Period.monthly
      ? DateTime(a.year, a.month + n)
      : DateTime(a.year, a.month, a.day + n * (p == Period.weekly ? 7 : 1));
}

int? parseAmount(String input) {
  final s = input.trim();
  if (!RegExp(r'^\d{1,10}(\.\d{1,2})?$').hasMatch(s)) return null;
  final parts = s.split('.');
  final value =
      int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  return value > 0 ? value : null;
}

String decimal(int v) =>
    "${v < 0 ? '-' : ''}${v.abs() ~/ 100}.${(v.abs() % 100).toString().padLeft(2, '0')}";
String rs(int v) {
  final parts = decimal(v).split('.');
  final whole = parts.first.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );
  return 'Rs $whole${parts.last == "00" ? "" : ".${parts.last}"}';
}

class Entry {
  final int? id;
  final String title, category;
  final bool income;
  final DateTime date;

  /// Always positive, in paisa. Direction is stored separately.
  final int amount;
  const Entry(
    this.title,
    this.category,
    this.income,
    this.date,
    this.amount, [
    this.id,
  ]);
  Map<String, Object> get row => {
    'title': title,
    'category': category,
    'income': income ? 1 : 0,
    'day': iso(date),
    'amount': amount,
  };
  factory Entry.read(Map<String, Object?> r) => Entry(
    r['title'] as String,
    r['category'] as String,
    r['income'] == 1,
    DateTime.parse(r['day'] as String),
    r['amount'] as int,
    r['id'] as int,
  );
}

class Report {
  final List<Entry> items;
  int income = 0, expense = 0;
  int get net => income - expense;
  final Map<String, int> spending = {};
  Report(List<Entry> all, DateTime date, Period period)
    : items = all
          .where((e) => start(e.date, period) == start(date, period))
          .toList() {
    for (final e in items) {
      if (e.income) {
        income += e.amount;
      } else {
        expense += e.amount;
        spending.update(
          e.category,
          (n) => n + e.amount,
          ifAbsent: () => e.amount,
        );
      }
    }
  }
}
