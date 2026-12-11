import 'package:intl/intl.dart';

class NumberFormatter {
  NumberFormatter._();

  static final NumberFormat _intFormat = NumberFormat('#,###', 'en_US');

  static String formatResult(double value) {
    if (value.isNaN) return 'خطأ رياضي';
    if (value.isInfinite) return 'ما لا نهاية';
    if (value == 0) return '0';

    final absVal = value.abs();
    if (absVal >= 1e12 || (absVal > 0 && absVal < 1e-8)) {
      return value
          .toStringAsExponential(6)
          .replaceAll(RegExp(r'0+e'), 'e')
          .replaceAll('.e', 'e');
    }

    if (value == value.roundToDouble() && absVal < 1e12) {
      return _intFormat.format(value.toInt());
    }

    String fixed = value.toStringAsFixed(10);
    fixed = fixed.replaceAll(RegExp(r'0+$'), '');
    fixed = fixed.replaceAll(RegExp(r'\.$'), '');

    final parts = fixed.split('.');
    final intPart = int.tryParse(parts[0]);
    if (intPart != null) {
      final formattedInt = _intFormat.format(intPart);
      if (parts.length > 1 && parts[1].isNotEmpty) {
        return '$formattedInt.${parts[1]}';
      }
      return formattedInt;
    }
    return fixed;
  }

  static String formatExpressionDisplay(String raw) {
    return raw
        .replaceAll('*', '×')
        .replaceAll('/', '÷')
        .replaceAll('pi', 'π')
        .replaceAll('sqrt(', '√(');
  }
}