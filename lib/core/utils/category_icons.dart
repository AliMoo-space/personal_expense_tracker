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
    'local_grocery_store' => Icons.local_grocery_store_outlined,
    'receipt_long' => Icons.receipt_long_outlined,
    'local_cafe' => Icons.local_cafe_outlined,
    'health_and_safety' => Icons.health_and_safety_outlined,
    'movie' => Icons.movie_outlined,
    'school' => Icons.school_outlined,
    'home' => Icons.home_outlined,
    'subscriptions' => Icons.subscriptions_outlined,
    'more_horiz' => Icons.more_horiz,
    'work' => Icons.work_outline,
    'laptop' => Icons.laptop_outlined,
    'emoji_events' => Icons.emoji_events_outlined,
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
    'local_grocery_store',
    'receipt_long',
    'local_cafe',
    'health_and_safety',
    'movie',
    'school',
    'home',
    'subscriptions',
    'work',
    'laptop',
    'emoji_events',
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
  /// Muted, harmonized with the Soft Minimal blue palette (decision
  /// D1): blue / green / coral / amber / neutral families at reduced
  /// saturation. Categories already stored keep their old colors;
  /// only future picks use this set.
  static const List<int> pickerColors = <int>[
    0xFF315F7D,
    0xFF4E7FA0,
    0xFF34866B,
    0xFF6FA287,
    0xFFD66C67,
    0xFFD08A7E,
    0xFFC18B43,
    0xFFC9A86A,
    0xFF8A7FA8,
    0xFF7D8A94,
    0xFF6B7F76,
    0xFF9C8B7A,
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
