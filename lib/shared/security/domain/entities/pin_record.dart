/// What is kept instead of the PIN.
final class PinRecord {
  const PinRecord({
    required this.salt,
    required this.hash,
    required this.iterations,
  });

  final List<int> salt;
  final List<int> hash;
  final int iterations;
}
