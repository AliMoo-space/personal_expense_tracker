import 'package:material_ui/material_ui.dart';

/// Maps the stored icon name of a category or payment method to a
/// Material icon, and offers the fixed choices for the icon/color
/// pickers. Unknown names fall back to a plain circle so a bad value
/// can never break the UI.
abstract final class CategoryIcons {
  static IconData fromName(String name) => switch (name) {
    'restaurant' => Icons.restaurant_outlined,
    'directions_car' => Icons.directions_car_outlined,
    'shopping_bag' => Icons.shopping_bag_outlined,
    'receipt_long' => Icons.receipt_long_outlined,
    'health_and_safety' => Icons.health_and_safety_outlined,
    'movie' => Icons.movie_outlined,
    'school' => Icons.school_outlined,
    'home' => Icons.home_outlined,
    'subscriptions' => Icons.subscriptions_outlined,
    'more_horiz' => Icons.more_horiz,
    'work' => Icons.work_outline,
    'laptop' => Icons.laptop_outlined,
    'business' => Icons.business_outlined,
    'trending_up' => Icons.trending_up_outlined,
    'card_giftcard' => Icons.card_giftcard_outlined,
    'flight' => Icons.flight_outlined,
    'sports' => Icons.sports_soccer_outlined,
    'pets' => Icons.pets_outlined,
    'phone' => Icons.phone_android_outlined,
    'wifi' => Icons.wifi_outlined,
    'bolt' => Icons.bolt_outlined,
    'local_gas_station' => Icons.local_gas_station_outlined,
    'medical' => Icons.medical_services_outlined,
    'book' => Icons.book_outlined,
    'music' => Icons.music_note_outlined,
    'savings' => Icons.savings_outlined,
    'payments' => Icons.payments_outlined,
    'account_balance' => Icons.account_balance_outlined,
    'credit_card' => Icons.credit_card_outlined,
    'account_balance_wallet' => Icons.account_balance_wallet_outlined,
    'money' => Icons.money_outlined,
    _ => Icons.circle_outlined,
  };

  /// Icon names offered in the category icon picker.
  static const List<String> pickerIcons = <String>[
    'restaurant',
    'directions_car',
    'shopping_bag',
    'receipt_long',
    'health_and_safety',
    'movie',
    'school',
    'home',
    'subscriptions',
    'work',
    'laptop',
    'business',
    'trending_up',
    'card_giftcard',
    'flight',
    'sports',
    'pets',
    'phone',
    'wifi',
    'bolt',
    'local_gas_station',
    'medical',
    'book',
    'music',
    'savings',
    'payments',
    'more_horiz',
  ];

  /// Colors offered in the category color picker (ARGB values).
  static const List<int> pickerColors = <int>[
    0xFFEF6C00,
    0xFF1976D2,
    0xFF7B1FA2,
    0xFFC62828,
    0xFF2E7D32,
    0xFF00838F,
    0xFFAD1457,
    0xFF6D4C41,
    0xFF455A64,
    0xFF1B5E20,
    0xFF00695C,
    0xFF757575,
  ];

  /// Icon for a payment method type.
  static IconData paymentMethodIcon(String type) => switch (type) {
    'cash' => Icons.money_outlined,
    'bank' => Icons.account_balance_outlined,
    'credit' => Icons.credit_card_outlined,
    'debit' => Icons.credit_card_outlined,
    'wallet' => Icons.account_balance_wallet_outlined,
    _ => Icons.payments_outlined,
  };
}
