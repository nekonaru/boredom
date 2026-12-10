import 'dart:async';

import 'package:flutter/widgets.dart';

/// App-wide calendar day.
///
/// One timer and one lifecycle observer feed every screen, so nothing keeps
/// showing yesterday's data after midnight or after the app is resumed.
/// Widgets listen through [ListenableBuilder] or by adding a listener, which
/// keeps it usable in tests that never call [start].
class DayClock extends ChangeNotifier with WidgetsBindingObserver {
  DayClock._();

  static final DayClock instance = DayClock._();

  DateTime _day = DateTime.now();
  Timer? _timer;

  /// Injectable clock for tests only.
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  DateTime get today => _day;

  /// Sortable key for the current day, used to trigger rebuilds.
  int get dayStamp => _day.year * 10000 + _day.month * 100 + _day.day;

  /// Starts the midnight timer and the resume observer. Safe to call twice.
  void start() {
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  /// Rechecks the date now. Notifies only when the calendar day changed.
  void refresh() {
    final now = this.now();
    final changed =
        now.year != _day.year || now.month != _day.month || now.day != _day.day;
    if (changed) {
      _day = now;
      notifyListeners();
    }
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final now = this.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(next.difference(now) + const Duration(seconds: 1), refresh);
  }
}
