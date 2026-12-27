import 'common.dart';

class Add extends StatefulWidget {
  final bool income;
  final Entry? entry;
  final VoidCallback done;
  const Add(this.income, this.entry, this.done, {super.key});
  @override
  State<Add> createState() => _AddState();
}

class _AddState extends State<Add> {
  final form = GlobalKey<FormState>();
  late bool income = widget.income;
  late DateTime date = widget.entry?.date ?? DateTime.now();
  late String category =
      widget.entry?.category ?? (income ? earnings : expenses).first;
  String title = '', value = '';
  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    final ok = await context.read<Book>().write(
      Entry(
        title,
        category,
        income,
        date,
        parseAmount(value)!,
        widget.entry?.id,
      ),
    );
    if (!mounted) return;
    toast(context, ok ? 'Transaction saved' : 'Unable to save. Please retry.');
    if (ok) widget.done();
  }

  @override
  Widget build(BuildContext c) {
    final busy = c.watch<Book>().busy;
    return Form(
      key: form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.entry == null ? 'New transaction' : 'Edit transaction',
              style: heading,
            ),
            gap,
            choice(
              [true, false],
              income,
              (i) => i ? 'Income' : 'Expense',
              (i) => setState(() {
                if (i != income) {
                  income = i;
                  category = (i ? earnings : expenses).first;
                }
              }),
            ),
            gap,
            TextFormField(
              initialValue: widget.entry?.title,
              maxLength: 100,
              decoration: InputDecoration(
                labelText: 'Title',
                hintText: income ? 'Design project' : 'Lunch',
              ),
              validator: (s) => s!.trim().isEmpty ? 'Enter a title' : null,
              onSaved: (s) => title = s!.trim(),
            ),
            TextFormField(
              initialValue: widget.entry == null
                  ? ''
                  : decimal(widget.entry!.amount),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: 'Rs ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (s) => parseAmount(s!) == null
                  ? 'Enter a positive amount, like 125.50'
                  : null,
              onSaved: (s) => value = s!,
            ),
            gap,
            DropdownButtonFormField<String>(
              key: ValueKey(income),
              initialValue: category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final name in income ? earnings : expenses)
                  DropdownMenuItem(value: name, child: Text(name)),
              ],
              onChanged: (s) => category = s!,
            ),
            gap,
            panel(
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(pretty(date)),
                trailing: const Icon(Icons.expand_more),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: c,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (mounted && picked != null) setState(() => date = picked);
                },
              ),
            ),
            gap,
            FilledButton(
              onPressed: busy ? null : save,
              child: busy
                  ? const CircularProgressIndicator()
                  : const Text('Save'),
            ),
            TextButton(
              onPressed: busy ? null : widget.done,
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
