import 'common.dart';
import '../services/export.dart';

/// Both tabs use one period selector so their totals always agree.
class Reports extends StatefulWidget {
  final bool breakdown;
  final DateTime now;
  final ValueChanged<Entry> edit;
  final bool showAll;
  const Reports(
    this.breakdown,
    this.now,
    this.edit, {
    super.key,
    this.showAll = false,
  });
  @override
  State<Reports> createState() => _ReportsState();
}

class _ReportsState extends State<Reports> {
  Period period = Period.daily;
  DateTime? cursor;
  bool sharing = false;
  late bool allDates = widget.showAll;
  Future<void> share(List<Entry> all) async {
    setState(() => sharing = true);
    try {
      await exportAll(all);
    } catch (_) {
      if (mounted) toast(context, 'Unable to share the CSV. Please retry.');
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final b = widget.breakdown;
    final all = c.watch<Book>().entries;
    final day = start(cursor ?? widget.now, period);
    final current = start(widget.now, period);
    final end = shift(day, period, 1);
    final label = switch (period) {
      Period.daily => pretty(day),
      Period.monthly => '${months[day.month - 1]} ${day.year}',
      Period.weekly =>
        '${pretty(day)} – ${pretty(DateTime(end.year, end.month, end.day - 1))}',
    };
    final r = Report(all, day, period);
    final list = allDates ? all : r.items;
    final cats = r.spending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final header = stack([
      Text(b ? 'Breakdown' : 'My Total', style: heading),
      gap,
      choice(
        b ? [Period.daily, Period.monthly, Period.weekly] : Period.values,
        period,
        (p) => switch (p) {
          Period.daily => 'Daily',
          Period.weekly => b ? 'This Week' : 'Weekly',
          Period.monthly => 'Monthly',
        },
        (p) => setState(() {
          cursor = null;
          period = p;
          allDates = false;
        }),
      ),
      Row(
        children: [
          IconButton(
            tooltip: 'Previous',
            onPressed: () => setState(() => cursor = shift(day, period, -1)),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: TextButton(
              onPressed: () => setState(() => cursor = null),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
          IconButton(
            tooltip: 'Next',
            onPressed: day.isBefore(current)
                ? () => setState(() => cursor = end)
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
      if (b) ...[
        panel(
          stack([
            const Text('Total expenses'),
            amount(r.expense, red, size: 28),
          ]),
        ),
        if (cats.isEmpty)
          empty(
            'No expenses in this period.\nYour spending by category will appear here.',
          ),
        for (final cat in cats)
          panel(
            stack([
              Row(
                children: [
                  Icon(icons[expenses.indexOf(cat.key)], color: teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      cat.key,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Flexible(child: amount(cat.value, ink)),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: cat.value / r.expense,
                      minHeight: 8,
                      color: teal,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${(cat.value * 100 / r.expense).toStringAsFixed(1)}%'),
                ],
              ),
            ]),
          ),
      ] else ...[
        panel(
          stack([
            Row(
              children: [
                Expanded(
                  child: stack([
                    const Text('Total income'),
                    amount(r.income, green),
                  ]),
                ),
                Expanded(
                  child: stack([
                    const Text('Total expense'),
                    amount(r.expense, red),
                  ]),
                ),
              ],
            ),
            const Divider(height: 26),
            const Text('Net balance'),
            amount(r.net, ink, size: 26),
          ]),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show all dates'),
          subtitle: const Text('Applies to the list only'),
          value: allDates,
          onChanged: (v) => setState(() => allDates = v),
        ),
        if (list.isEmpty)
          empty(
            'No transactions to display.\nChoose another period or add an entry.',
          ),
      ],
    ]);
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            key: ValueKey((period, day, allDates)),
            padding: const EdgeInsets.all(18),
            itemCount: b ? 1 : list.length + 1,
            itemBuilder: (c, i) {
              if (i == 0) return header;
              final e = list[i - 1];
              return stack([
                if (i == 1 || list[i - 2].date != e.date)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      pretty(e.date),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                transaction(c, e, widget.edit, actions: true),
              ]);
            },
          ),
        ),
        if (!b)
          Padding(
            padding: const EdgeInsets.all(10),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: sharing || all.isEmpty ? null : () => share(all),
                icon: const Icon(Icons.ios_share),
                label: Text(
                  sharing ? 'Preparing…' : 'Export to CSV • All records',
                ),
              ),
            ),
          ),
      ],
    );
  }
}
