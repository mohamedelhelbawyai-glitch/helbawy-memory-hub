/// How long the app may stay in the background before it asks again.
enum LockAfter {
  immediately(0),
  oneMinute(1),
  fiveMinutes(5),
  fifteenMinutes(15);

  const LockAfter(this.minutes);

  final int minutes;

  Duration get duration => Duration(minutes: minutes);

  static LockAfter fromMinutes(int? minutes) => values.firstWhere(
    (option) => option.minutes == minutes,
    orElse: () => oneMinute,
  );
}
