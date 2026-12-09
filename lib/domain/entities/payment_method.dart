import 'package:equatable/equatable.dart';

/// The kind of a payment method. Stored as text in the database.
enum PaymentMethodType { cash, bank, credit, debit, wallet, other }

/// A payment method a transaction can be linked to.
///
/// No real banking integration: this is only a label the user picks
/// when recording a transaction. [isActive] lets the user disable a
/// method without deleting it (old transactions keep their link).
class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    required this.createdAt,
  });

  final int id;
  final String name;
  final PaymentMethodType type;
  final bool isActive;
  final DateTime createdAt;

  PaymentMethod copyWith({
    int? id,
    String? name,
    PaymentMethodType? type,
    bool? isActive,
    DateTime? createdAt,
  }) => PaymentMethod(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => <Object?>[id, name, type, isActive, createdAt];
}
