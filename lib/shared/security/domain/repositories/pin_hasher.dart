import '../entities/pin_record.dart';

abstract interface class PinHasher {
  Future<PinRecord> create(String pin);

  Future<bool> matches(String pin, PinRecord record);
}
