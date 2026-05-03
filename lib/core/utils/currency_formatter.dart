// lib/core/utils/currency_formatter.dart
// DragonFist — Indian Rupee currency formatting utility.

import 'package:intl/intl.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Returns "₹1,500" format.
  static String format(num amount) => _inr.format(amount);

  /// Returns "₹1,500.00" format (for receipts).
  static String formatDecimal(num amount) => _inrDecimal.format(amount);

  /// Compact: "₹1.5K", "₹2L"
  static String compact(num amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    }
    if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return format(amount);
  }
}
