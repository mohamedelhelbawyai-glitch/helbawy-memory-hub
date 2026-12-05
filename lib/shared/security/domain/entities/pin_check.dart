sealed class PinCheck {
  const PinCheck();
}

final class PinAccepted extends PinCheck {
  const PinAccepted();
}

final class PinRejected extends PinCheck {
  const PinRejected(this.triesLeft);

  /// Wrong PINs still allowed before a wait.
  final int triesLeft;
}

final class PinBlocked extends PinCheck {
  const PinBlocked(this.waitUntil);

  final DateTime waitUntil;
}
