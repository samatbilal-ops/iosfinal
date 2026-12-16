import 'dart:async';

import 'package:flutter/foundation.dart';

/// Runs [action] only after the user stopped typing for [delay].
/// Every new call cancels the previous timer.
class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 400)});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
