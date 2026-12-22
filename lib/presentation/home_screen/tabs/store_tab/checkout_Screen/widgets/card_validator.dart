/// دوال التحقق من بيانات الكارت.
/// كل دالة بترجع null لو القيمة صح، أو رسالة الخطأ.
class CardValidators {
  CardValidators._();

  static String? cardNumber(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.isEmpty) return 'Card number is required';
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Card number must contain digits only';
    }
    if (digits.length != 16) return 'Card number must be 16 digits';
    if (!_passesLuhn(digits)) return 'Invalid card number';
    return null;
  }

  static bool _passesLuhn(String digits) {
    int sum = 0;
    bool alternate = false;
    for (int i = digits.length - 1; i >= 0; i--) {
      int n = int.parse(digits[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  static String? expiryDate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Expiry date is required';

    final match = RegExp(r'^(\d{2})\s*/\s*(\d{2})$').firstMatch(text);
    if (match == null) return 'Use format MM/YY';

    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Invalid month';

    final lastDayOfExpiry = DateTime(year, month + 1, 0, 23, 59, 59);
    if (lastDayOfExpiry.isBefore(DateTime.now())) return 'Card has expired';
    return null;
  }

  static String? cvv(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'CVV is required';
    if (!RegExp(r'^\d{3,4}$').hasMatch(text)) {
      return 'CVV must be 3 or 4 digits';
    }
    return null;
  }
}