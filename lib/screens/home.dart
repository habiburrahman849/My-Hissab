import 'common.dart';

class Home extends StatelessWidget {
  final DateTime now;
  final ValueChanged<bool> add;
  final VoidCallback history;
  const Home(this.now, this.add, this.history, {super.key});
  @override
  Widget build(BuildContext c) {
    final all = c.watch<Book>().entries;
    final r = Report(all, now, Period.daily);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}',
          style: heading,
        ),
        gap,
        panel(
          stack([
            const Text(
              "Today's balance  ·  PKR",
              style: TextStyle(color: Colors.white),
            ),
            amount(r.net, Colors.white, size: 36),
            const Divider(height: 32, color: Colors.white30),
            Row(
              children: [
                for (final i in [true, false])
                  Expanded(
                    child: stack([
                      Text(
                        i ? '↙ Income' : '↗ Expense',
                        style: const TextStyle(color: Colors.white),
                      ),
                      amount(
                        i ? r.income : r.expense,
                        i ? const Color(0xffb5fbd9) : const Color(0xffffcebb),
                      ),
                    ]),
                  ),
              ],
            ),
          ]),
          color: const Color(0xff086e66),
        ),
        Row(
          children: [
            for (final i in [true, false])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: i
                          ? const Color(0xffdaf6ea)
                          : const Color(0xffffe7dc),
                      foregroundColor: i ? green : red,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 4,
                      ),
                    ),
                    onPressed: () => add(i),
                    child: Text(i ? '+ Income' : '+ Expense'),
                  ),
                ),
              ),
          ],
        ),
        gap,
        Row(
          children: [
            const Expanded(child: Text('Recent transactions', style: heading)),
            TextButton(onPressed: history, child: const Text('View all')),
          ],
        ),
        gap,
        if (all.isEmpty)
          empty(
            'Your diary is ready.\nAdd your first income or expense above.',
          ),
        for (final e in all.take(8)) transaction(c, e, (_) {}),
      ],
    );
  }
}
