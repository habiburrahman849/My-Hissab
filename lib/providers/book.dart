import 'package:flutter/foundation.dart';

import '../models/entry.dart';
import '../repositories/ledger.dart';

class Book extends ChangeNotifier {
  final Ledger ledger;
  Book(this.ledger);
  List<Entry> entries = [];
  bool loading = true, failed = false, busy = false;
  Future<void> load() async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      await ledger.open();
      entries = await ledger.read();
    } catch (_) {
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> write(Entry e, {bool delete = false}) async {
    if (busy) return false;
    busy = true;
    notifyListeners();
    try {
      if (delete) {
        await ledger.remove(e.id!);
      } else {
        await ledger.save(e);
      }
      try {
        entries = await ledger.read();
      } catch (_) {
        failed = true;
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
