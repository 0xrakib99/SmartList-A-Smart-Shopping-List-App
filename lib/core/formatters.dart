String dateText(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Converts Bangla digits (০-৯) to Latin digits so number fields accept
/// input from a Bangla keyboard.
String normalizeDigits(String input) {
  const banglaDigits = '০১২৩৪৫৬৭৮৯';
  final buffer = StringBuffer();
  for (final char in input.split('')) {
    final index = banglaDigits.indexOf(char);
    buffer.write(index >= 0 ? '$index' : char);
  }
  return buffer.toString();
}

String formatBdt(double value) {
  final fixed = value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
  final parts = fixed.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
  }
  if (parts.length > 1) buffer.write('.${parts[1]}');
  return '৳$buffer';
}

String formatQuantity(double value) {
  if (value % 1 == 0) return value.toInt().toString();
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
