import 'dart:async';

import 'package:flutter/foundation.dart';

import 'screens/common.dart';
import 'screens/home.dart';
import 'screens/add.dart';
import 'screens/reports.dart';
import 'repositories/ledger.dart';
import 'services/reminders.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => Book(Ledger())..load(),
    child: const Hissab(),
  ),
);

class MondayCalendar extends DefaultMaterialLocalizations {
  const MondayCalendar();
  @override
  int get firstDayOfWeekIndex => 1;
}

class MondayDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const MondayDelegate();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';
  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const MondayCalendar());
  @override
  bool shouldReload(MondayDelegate old) => false;
}

class Hissab extends StatelessWidget {
  const Hissab({super.key});
  @override
  Widget build(BuildContext c) => MaterialApp(
    title: 'My Hissab',
    debugShowCheckedModeBanner: false,
    localizationsDelegates: const [MondayDelegate()],
    themeMode: ThemeMode.light,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: teal)
          .copyWith(primary: teal),
      scaffoldBackgroundColor: const Color(0xfff4f8f7),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(0, 54)),
          backgroundColor: WidgetStatePropertyAll(Color(0xff08786e)),
        ),
      ),
    ),
    home: const Shell(),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int tab = 0;
  bool income = false, showAll = false;
  Entry? editing;
  DateTime now = DateTime.now();
  late Timer timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final enabled = await Reminders().schedule();
        if (!enabled && mounted)
          toast(
            context,
            'Notifications disabled. Enable them in Android settings for reminders.',
          );
      } catch (_) {
        if (mounted)
          toast(
            context,
            'Reminders unavailable. Your diary still works offline.',
          );
      }
    });
  }

  void refresh() {
    final d = DateTime.now();
    if (iso(now) != iso(d)) setState(() => now = d);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer.cancel();
    super.dispose();
  }

  void go(int i, {bool positive = false, Entry? entry, bool all = false}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      tab = i;
      income = entry?.income ?? positive;
      editing = entry;
      showAll = all;
      now = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext c) {
    final book = c.watch<Book>();
    final page = switch (tab) {
      0 => Home(now, (i) => go(1, positive: i), () => go(3, all: true)),
      1 => Add(income, editing, () => go(0), key: ValueKey(editing?.id)),
      _ => Reports(
        tab == 2,
        now,
        (e) => go(1, entry: e),
        showAll: showAll,
        key: ValueKey(tab),
      ),
    };
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) go(0);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: teal),
              SizedBox(width: 8),
              Text('My Hissab', style: heading),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: book.loading
                  ? const Center(child: CircularProgressIndicator())
                  : book.failed
                  ? Center(
                      child: FilledButton(
                        onPressed: book.load,
                        child: const Text('Storage unavailable • Retry'),
                      ),
                    )
                  : page,
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            if (i != tab) go(i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              label: 'Add',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_small_outlined),
              label: 'Breakdown',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'My Total',
            ),
          ],
        ),
      ),
    );
  }
}
