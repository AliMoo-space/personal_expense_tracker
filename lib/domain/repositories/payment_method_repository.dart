import '../entities/payment_method.dart';

/// Abstract store for payment methods. Default methods are seeded on
/// first use. Methods are disabled rather than deleted so old
/// transactions keep their link.
abstract class PaymentMethodRepository {
  /// Seeds the default methods (Cash, Bank Account, Credit Card, Debit
  /// Card, Mobile Wallet) when the table is empty. No-op otherwise.
  Future<void> ensureDefaults();

  /// All methods, active first, ordered by name.
  Future<List<PaymentMethod>> getAllPaymentMethods();

  /// Only the methods the user can still pick for new transactions.
  Future<List<PaymentMethod>> getActivePaymentMethods();

  Future<PaymentMethod?> getPaymentMethodById(int id);

  /// Adds a method. Fails with [ValidationFailure] when the name is
  /// empty or already exists.
  Future<PaymentMethod> addPaymentMethod({
    required String name,
    required PaymentMethodType type,
  });

  /// Renames a method and/or changes its type.
  Future<PaymentMethod> updatePaymentMethod({
    required int id,
    required String name,
    required PaymentMethodType type,
  });

  /// Enables or disables a method. Disabled methods stay linked to
  /// their old transactions but cannot be picked for new ones.
  Future<void> setPaymentMethodActive(int id, bool isActive);
}
