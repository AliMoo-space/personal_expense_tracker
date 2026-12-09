/// Device authentication for the optional app lock. The
/// implementation wraps `local_auth`; every platform failure is
/// reported as `false`, never thrown, so a device without biometrics
/// simply reports unavailable instead of crashing the app.
abstract class BiometricLockService {
  /// Whether the device can authenticate right now (a biometric is
  /// enrolled, or a device PIN/pattern exists as fallback).
  Future<bool> isAvailable();

  /// Shows the system prompt. Returns true only when the user passes
  /// it. [reason] is shown by the system prompt.
  Future<bool> authenticate({required String reason});
}
