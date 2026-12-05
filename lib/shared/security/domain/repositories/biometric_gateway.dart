abstract interface class BiometricGateway {
  Future<bool> isAvailable();

  Future<bool> authenticate(String reason);
}
