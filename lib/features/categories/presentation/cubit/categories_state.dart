import 'package:equatable/equatable.dart';

import '../../../../domain/entities/category.dart';

/// State of the categories feature.
class CategoriesState extends Equatable {
  const CategoriesState({
    required this.categories,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory CategoriesState.initial() => const CategoriesState(
    categories: <Category>[],
    isLoading: true,
  );

  final List<Category> categories;
  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  List<Category> get incomeCategories => categories
      .where((c) => c.type == CategoryType.income)
      .toList();
  List<Category> get expenseCategories => categories
      .where((c) => c.type == CategoryType.expense)
      .toList();

  /// Replacement candidates for deleting [category]: same-type
  /// categories except itself, preferring "Other" first.
  List<Category> moveTargetsFor(Category category) {
    final sameType = categories
        .where((c) => c.type == category.type && c.id != category.id)
        .toList();
    sameType.sort((a, b) {
      if (a.name == 'Other' && b.name != 'Other') return -1;
      if (b.name == 'Other' && a.name != 'Other') return 1;
      return a.name.compareTo(b.name);
    });
    return sameType;
  }

  CategoriesState copyWith({
    List<Category>? categories,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => CategoriesState(
    categories: categories ?? this.categories,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    categories,
    isLoading,
    isSaving,
    errorCode,
  ];
}
