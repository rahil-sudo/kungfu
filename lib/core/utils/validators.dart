// lib/core/utils/validators.dart
// DragonFist — Form field validator functions.
// Each validator returns null (valid) or an error string.

abstract final class Validators {
  /// Required field — must not be null or empty.
  static String? required(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  /// Basic email format check.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');
    if (!re.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  /// Password minimum length.
  static String? password(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  /// 10-digit Indian mobile number.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) return 'Enter a valid 10-digit phone number';
    return null;
  }

  /// Positive number (for fees).
  static String? positiveNumber(String? value, {String label = 'Amount'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final n = num.tryParse(value.trim());
    if (n == null) return 'Enter a valid number';
    if (n <= 0) return '$label must be greater than 0';
    return null;
  }

  /// Minimum character count.
  static String? minLength(String? value, int min, {String label = 'Field'}) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    if (value.trim().length < min) return '$label must be at least $min characters';
    return null;
  }
}
