import 'package:flutter/material.dart';

// The categories table saves an icon as text (for example "school") and a
// colour as a number (for example 0xFF2055AC). These helpers turn them back
// into things Flutter can draw.

// Every icon a category can have (the icon catalogue in Add Category),
// grouped so similar icons sit together. The first 9 are the demo ones.
const Map<String, IconData> categoryIcons = {
  // demo categories
  'receipt_long': Icons.receipt_long_outlined,
  'local_drink': Icons.local_drink_outlined,
  'directions_bus': Icons.directions_bus_outlined,
  'shopping_cart': Icons.shopping_cart_outlined,
  'people': Icons.people_outline,
  'pets': Icons.pets,
  'map': Icons.map_outlined,
  'school': Icons.school_outlined,
  'play_circle': Icons.play_circle_outline,
  // food
  'restaurant': Icons.restaurant,
  'local_cafe': Icons.local_cafe_outlined,
  'fastfood': Icons.fastfood_outlined,
  'local_grocery_store': Icons.local_grocery_store_outlined,
  'bakery': Icons.bakery_dining_outlined,
  // home and bills
  'home': Icons.home_outlined,
  'bolt': Icons.bolt,
  'water_drop': Icons.water_drop_outlined,
  'wifi': Icons.wifi,
  'phone': Icons.phone_android,
  'build': Icons.build_outlined,
  'chair': Icons.chair_outlined,
  // transport
  'directions_car': Icons.directions_car_outlined,
  'two_wheeler': Icons.two_wheeler,
  'local_gas_station': Icons.local_gas_station_outlined,
  'flight': Icons.flight,
  'directions_boat': Icons.directions_boat_outlined,
  // health and family
  'local_hospital': Icons.local_hospital_outlined,
  'medication': Icons.medication_outlined,
  'fitness_center': Icons.fitness_center,
  'child_care': Icons.child_care,
  'favorite': Icons.favorite_outline,
  'elderly': Icons.elderly,
  // money
  'savings': Icons.savings_outlined,
  'payments': Icons.payments_outlined,
  'credit_card': Icons.credit_card,
  'account_balance': Icons.account_balance_outlined,
  'send_money': Icons.send_to_mobile_outlined,
  'business': Icons.business_center_outlined,
  // fun and shopping
  'checkroom': Icons.checkroom,
  'card_giftcard': Icons.card_giftcard,
  'sports_esports': Icons.sports_esports_outlined,
  'music_note': Icons.music_note_outlined,
  'movie': Icons.movie_outlined,
  'celebration': Icons.celebration_outlined,
  'church': Icons.church_outlined,
  'spa': Icons.spa_outlined,
  'menu_book': Icons.menu_book_outlined,
  'devices': Icons.devices_outlined,
  'category': Icons.category_outlined,
};

IconData categoryIcon(String? name) {
  return categoryIcons[name] ?? Icons.category_outlined;
}

Color categoryColor(int? value) {
  return Color(value ?? 0xFF2055AC);
}
