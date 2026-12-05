import 'dart:async';

import 'package:flutter/foundation.dart';

/// Tells the router to re-run its redirect whenever one of [streams] emits.
class RefreshListenable extends ChangeNotifier {
  RefreshListenable(List<Stream<Object?>> streams) {
    _subscriptions = [
      for (final stream in streams) stream.listen((_) => notifyListeners()),
    ];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
