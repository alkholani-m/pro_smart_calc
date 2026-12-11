import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';
import '../core/utils/number_formatter.dart';

class MathEngine {
  MathEngine._();

  static String? evaluateLive(String expression, {required bool isDegree}) {
    final cleaned = expression.trim();
    if (cleaned.isEmpty) return null;

    // لا نحسب المعاينة الحية إذا كان التعبير مجرد رقم مفرد بدون عمليات
    final hasOperator = RegExp(r'[+\-*/^%()]|sin|cos|tan|log|ln|sqrt|pi|e|!')
        .hasMatch(cleaned);
    if (!hasOperator) return null;

    final result = evaluate(cleaned, isDegree: isDegree);
    if (result == null) return null;
    return NumberFormatter.formatResult(result);
  }

  static double? evaluate(String rawExpression, {required bool isDegree}) {
    try {
      String expr = rawExpression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-')
          .replaceAll('π', '(${math.pi})')
          .replaceAll('√(', 'sqrt(')
          .replaceAll(' ', '');

      if (expr.isEmpty) return null;

      // حذف أي عامل حسابي زائد في نهاية التعبير أثناء الكتابة الحية
      while (expr.isNotEmpty && RegExp(r'[+\-*/^.(]$').hasMatch(expr)) {
        expr = expr.substring(0, expr.length - 1);
      }
      if (expr.isEmpty) return null;

      // إغلاق الأقواس المفتوحة تلقائياً للمعاينة والحساب السلس
      final openCount = '('.allMatches(expr).length;
      final closeCount = ')'.allMatches(expr).length;
      if (openCount > closeCount) {
        expr += ')' * (openCount - closeCount);
      } else if (closeCount > openCount) {
        return null;
      }

      // معالجة الضرب الضمني مثل 2(3) أو 2π أو (2)(3)
      expr = expr.replaceAllMapped(
        RegExp(r'(\d|\))(\(|sin|cos|tan|log|ln|sqrt)'),
        (m) => '${m[1]}*${m[2]}',
      );
      expr = expr.replaceAllMapped(
        RegExp(r'\)(\d)'),
        (m) => ')*${m[1]}',
      );

      // معالجة النسبة المئوية X% -> (X/100)
      expr = expr.replaceAllMapped(
        RegExp(r'(\d+(?:\.\d+)?)%'),
        (m) => '(${m[1]}/100)',
      );

      // معالجة المضروب n!
      expr = _resolveFactorials(expr);

      // تحويل الثابت e
      expr = expr.replaceAllMapped(
        RegExp(r'(?<![a-zA-Z])e(?![a-zA-Z])'),
        (_) => '(${math.e})',
      );

      // معالجة log الأساس 10
      expr = _replaceLog10(expr);

      // معالجة الدوال المثلثية بالدرجات DEG عند تفعيلها
      if (isDegree) {
        expr = _convertTrigToRadians(expr);
      }

      final parser = Parser();
      final parsed = parser.parse(expr);
      final cm = ContextModel();
      final double evalResult = parsed.evaluate(EvaluationType.REAL, cm);

      if (evalResult.isNaN || evalResult.isInfinite) return null;

      // تقريب أخطاء الفاصلة العائمة الدقيقة مثل sin(180) -> 0
      if (evalResult.abs() < 1e-12) return 0.0;
      return evalResult;
    } catch (_) {
      return null;
    }
  }

  static String _resolveFactorials(String input) {
    String current = input;
    final regex = RegExp(r'(\d+)!');
    while (regex.hasMatch(current)) {
      current = current.replaceAllMapped(regex, (m) {
        final n = int.tryParse(m[1] ?? '') ?? 0;
        if (n < 0 || n > 170) return 'NaN';
        double fact = 1;
        for (int i = 2; i <= n; i++) {
          fact *= i;
        }
        return fact.toString();
      });
    }
    return current;
  }

  static String _replaceLog10(String input) {
    String result = input;
    int index = result.indexOf('log(');
    while (index != -1) {
      final endIdx = _findMatchingParen(result, index + 3);
      if (endIdx == -1) break;
      final inner = result.substring(index + 4, endIdx);
      final replacement = '(ln($inner)/ln(10))';
      result = result.replaceRange(index, endIdx + 1, replacement);
      index = result.indexOf('log(', index + replacement.length);
    }
    return result;
  }

  static String _convertTrigToRadians(String input) {
    String result = input;
    for (final fn in ['sin', 'cos', 'tan']) {
      int index = result.indexOf('$fn(');
      while (index != -1) {
        final openParenIdx = index + fn.length;
        final closeParenIdx = _findMatchingParen(result, openParenIdx);
        if (closeParenIdx == -1) break;
        final inner = result.substring(openParenIdx + 1, closeParenIdx);
        final replacement = '$fn((($inner)*(${math.pi})/180))';
        result = result.replaceRange(index, closeParenIdx + 1, replacement);
        index = result.indexOf('$fn(', index + replacement.length);
      }
    }
    return result;
  }

  static int _findMatchingParen(String text, int openIndex) {
    int depth = 0;
    for (int i = openIndex; i < text.length; i++) {
      if (text[i] == '(') depth++;
      if (text[i] == ')') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }
}