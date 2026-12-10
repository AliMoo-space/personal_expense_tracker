import 'package:equatable/equatable.dart';

/// Income, expense, or savings category.
enum CategoryType { income, expense, savings }

/// A transaction category.
///
/// [icon] is the stored name of a Material icon (see
/// core/utils/category_icons.dart) and [color] is an ARGB color value.
/// [isDefault] is a legacy flag: categories restored from an old
/// backup may carry it, but the app never creates default categories
/// — every category is created by the user.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.isDefault,
    required this.createdAt,
  });

  final int id;
  final String name;
  final CategoryType type;
  final String icon;

  /// ARGB color value.
  final int color;
  final bool isDefault;
  final DateTime createdAt;

  Category copyWith({
    int? id,
    String? name,
    CategoryType? type,
    String? icon,
    int? color,
    bool? isDefault,
    DateTime? createdAt,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    type,
    icon,
    color,
    isDefault,
    createdAt,
  ];
}
