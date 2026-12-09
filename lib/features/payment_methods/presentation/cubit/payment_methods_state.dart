import 'package:equatable/equatable.dart';

import '../../../../domain/entities/payment_method.dart';

/// State of the payment-methods feature.
class PaymentMethodsState extends Equatable {
  const PaymentMethodsState({
    required this.methods,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory PaymentMethodsState.initial() => const PaymentMethodsState(
    methods: <PaymentMethod>[],
    isLoading: true,
  );

  final List<PaymentMethod> methods;
  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  List<PaymentMethod> get activeMethods =>
      methods.where((m) => m.isActive).toList();

  PaymentMethodsState copyWith({
    List<PaymentMethod>? methods,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => PaymentMethodsState(
    methods: methods ?? this.methods,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    methods,
    isLoading,
    isSaving,
    errorCode,
  ];
}
