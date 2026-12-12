import 'package:intl/intl.dart';

// Formats used by every screen, so money and dates always look the same.

// Whole pesos show no cents, like the Figma design: "₱ 8,500".
// Amounts with cents keep both digits: "₱ 8,956.25", "₱ 150.50".
final NumberFormat _withCents = NumberFormat('#,##0.00', 'en_PH');
final NumberFormat _wholePesos = NumberFormat('#,##0', 'en_PH');

final DateFormat _dateFormat = DateFormat('MMM d, y');
final DateFormat _timeFormat = DateFormat('h:mm a');
final DateFormat _isoFormat = DateFormat("yyyy-MM-dd'T'HH:mm");

// True when the amount has no centavos (8500.00 -> true, 8956.25 -> false).
bool _isWhole(double amount) => (amount * 100).round() % 100 == 0;

// 8956.25 -> "₱ 8,956.25", 8500 -> "₱ 8,500", -180 -> "-₱ 180"
String formatPeso(double amount) {
  final sign = amount < 0 ? '-' : '';
  return '$sign₱ ${formatNumber(amount.abs())}';
}

// 16250 -> "16,250", 4234.12 -> "4,234.12" (for "16,250 PHP expenses")
String formatNumber(double amount) {
  return _isWhole(amount)
      ? _wholePesos.format(amount.round())
      : _withCents.format(amount);
}

// "2026-06-03T15:26" -> "Jun 3, 2026"
String formatDate(String iso) {
  return _dateFormat.format(DateTime.parse(iso));
}

// "2026-06-03T15:26" -> "3:26 PM"
String formatTime(String iso) {
  return _timeFormat.format(DateTime.parse(iso));
}

// DateTime -> "2026-06-03T15:26" (the text saved in the database)
String toIsoText(DateTime dateTime) {
  return _isoFormat.format(dateTime);
}
