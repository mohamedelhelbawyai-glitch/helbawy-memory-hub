import 'dart:async';

/// Announces that stored data changed, so every screen that shows it can
/// reload. It holds no data: it only says "something changed".
final class DataChanges {
  final _controller = StreamController<void>.broadcast();

  Stream<void> get changes => _controller.stream;

  void notify() {
    if (!_controller.isClosed) _controller.add(null);
  }

  void close() => _controller.close();
}
