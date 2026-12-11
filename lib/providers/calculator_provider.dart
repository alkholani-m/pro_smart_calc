import 'package:flutter/material.dart';
import '../core/utils/number_formatter.dart';
import '../data/models/history_item.dart';
import '../data/services/storage_service.dart';
import '../logic/math_engine.dart';

class ReceiptEntry {
  final String id;
  String description;
  double amount;
  bool isAddition; // true = (+) إضافة، false = (-) خصم

  ReceiptEntry({
    required this.id,
    this.description = '',
    this.amount = 0.0,
    this.isAddition = true,
  });
}

class CalculatorProvider extends ChangeNotifier {
  final StorageService _storage;

  String _expression = '';
  String _livePreview = '';
  String _errorText = '';
  bool _isScientificExpanded = false;
  bool _isReceiptMode = false;
  late bool _isDegree;
  late List<HistoryItem> _history;
  bool _justEvaluated = false;

  // بيانات مفكرة الفواتير الذكية
  final List<ReceiptEntry> _receiptEntries = [
    ReceiptEntry(id: 'init_1', description: '', amount: 0, isAddition: true),
  ];

  // رد نداء لفتح الخزنة السرية عند إدخال الرمز الصحيح متبوعاً بـ (=)
  VoidCallback? onVaultUnlocked;

  CalculatorProvider(this._storage) {
    _isDegree = _storage.getIsDegree();
    _history = _storage.getHistory();
  }

  String get expression => _expression;
  String get livePreview => _livePreview;
  String get errorText => _errorText;
  bool get isScientificExpanded => _isScientificExpanded;
  bool get isReceiptMode => _isReceiptMode;
  bool get isDegree => _isDegree;
  List<HistoryItem> get history => List.unmodifiable(_history);
  List<ReceiptEntry> get receiptEntries => List.unmodifiable(_receiptEntries);

  double get receiptTotal {
    double sum = 0.0;
    for (final item in _receiptEntries) {
      if (item.isAddition) {
        sum += item.amount;
      } else {
        sum -= item.amount;
      }
    }
    return sum;
  }

  String get receiptTotalFormatted => NumberFormatter.formatResult(receiptTotal);

  void toggleReceiptMode() {
    _isReceiptMode = !_isReceiptMode;
    if (_isReceiptMode) {
      _isScientificExpanded = false;
    }
    notifyListeners();
  }

  void toggleScientificPanel() {
    _isScientificExpanded = !_isScientificExpanded;
    if (_isScientificExpanded) {
      _isReceiptMode = false;
    }
    notifyListeners();
  }

  Future<void> toggleAngleUnit() async {
    _isDegree = !_isDegree;
    _recalculateLive();
    notifyListeners();
    await _storage.saveIsDegree(_isDegree);
  }

  // --- دوال مفكرة الفواتير الذكية ---
  void addReceiptRow({String presetDescription = '', bool isAddition = true}) {
    _receiptEntries.add(
      ReceiptEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        description: presetDescription,
        amount: 0.0,
        isAddition: isAddition,
      ),
    );
    notifyListeners();
  }

  void applyQuickFillToEmptyOrNew(String label, {bool isAddition = true}) {
    final emptyIdx = _receiptEntries.indexWhere(
      (e) => e.description.trim().isEmpty && e.amount == 0,
    );
    if (emptyIdx != -1) {
      _receiptEntries[emptyIdx].description = label;
      _receiptEntries[emptyIdx].isAddition = isAddition;
    } else {
      _receiptEntries.add(
        ReceiptEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          description: label,
          amount: 0.0,
          isAddition: isAddition,
        ),
      );
    }
    notifyListeners();
  }

  void updateReceiptDescription(String id, String text) {
    final idx = _receiptEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _receiptEntries[idx].description = text;
    }
  }

  void updateReceiptAmount(String id, String rawAmount) {
    final idx = _receiptEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      final parsed = double.tryParse(rawAmount.trim()) ?? 0.0;
      _receiptEntries[idx].amount = parsed;
      notifyListeners();
    }
  }

  void toggleReceiptSign(String id) {
    final idx = _receiptEntries.indexWhere((e) => e.id == id);
    if (idx != -1) {
      _receiptEntries[idx].isAddition = !_receiptEntries[idx].isAddition;
      notifyListeners();
    }
  }

  void removeReceiptRow(String id) {
    if (_receiptEntries.length <= 1) {
      _receiptEntries[0].description = '';
      _receiptEntries[0].amount = 0.0;
      _receiptEntries[0].isAddition = true;
    } else {
      _receiptEntries.removeWhere((e) => e.id == id);
    }
    notifyListeners();
  }

  void clearReceipt() {
    _receiptEntries
      ..clear()
      ..add(
        ReceiptEntry(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          description: '',
          amount: 0.0,
          isAddition: true,
        ),
      );
    notifyListeners();
  }

  String buildFormattedReceiptText() {
    final buffer = StringBuffer();
    buffer.writeln('🧾 كشف حساب - KAWLANI Calculator');
    buffer.writeln('────────────────────────');
    int counter = 1;
    for (final item in _receiptEntries) {
      if (item.amount == 0 && item.description.trim().isEmpty) continue;
      final title = item.description.trim().isEmpty
          ? 'بند #$counter'
          : item.description.trim();
      final sign = item.isAddition ? '+' : '-';
      final amt = NumberFormatter.formatResult(item.amount);
      buffer.writeln('$counter. $title : $sign$amt');
      counter++;
    }
    buffer.writeln('────────────────────────');
    buffer.writeln('الإجمالي الصافي: $receiptTotalFormatted');
    return buffer.toString();
  }

  // --- دوال الحاسبة القياسية والعلمية ---
  void appendToken(String token) {
    _errorText = '';

    if (_justEvaluated) {
      final isOperator = ['+', '−', '×', '÷', '^', '%', '!'].contains(token);
      if (!isOperator) {
        _expression = '';
      }
      _justEvaluated = false;
    }

    if (_expression.isNotEmpty && ['+', '−', '×', '÷', '^'].contains(token)) {
      final lastChar = _expression[_expression.length - 1];
      if (['+', '−', '×', '÷', '^'].contains(lastChar)) {
        _expression =
            _expression.substring(0, _expression.length - 1) + token;
        _recalculateLive();
        notifyListeners();
        return;
      }
    }

    if (token == '.') {
      final parts = _expression.split(RegExp(r'[+\-−×÷^()]'));
      if (parts.isNotEmpty && parts.last.contains('.')) {
        return;
      }
      if (parts.isEmpty || parts.last.isEmpty) {
        _expression += '0.';
        _recalculateLive();
        notifyListeners();
        return;
      }
    }

    _expression += token;
    _recalculateLive();
    notifyListeners();
  }

  void appendParenthesis() {
    _errorText = '';
    if (_justEvaluated) {
      _expression = '';
      _justEvaluated = false;
    }

    final openCount = '('.allMatches(_expression).length;
    final closeCount = ')'.allMatches(_expression).length;

    if (openCount > closeCount &&
        _expression.isNotEmpty &&
        RegExp(r'[\d)πe!%]$').hasMatch(_expression)) {
      _expression += ')';
    } else {
      _expression += '(';
    }

    _recalculateLive();
    notifyListeners();
  }

  void deleteLast() {
    _errorText = '';
    _justEvaluated = false;
    if (_expression.isEmpty) return;

    const functions = ['sin(', 'cos(', 'tan(', 'log(', 'ln(', 'sqrt(', '√('];
    for (final fn in functions) {
      if (_expression.endsWith(fn)) {
        _expression = _expression.substring(0, _expression.length - fn.length);
        _recalculateLive();
        notifyListeners();
        return;
      }
    }

    _expression = _expression.substring(0, _expression.length - 1);
    _recalculateLive();
    notifyListeners();
  }

  void clearAll() {
    _expression = '';
    _livePreview = '';
    _errorText = '';
    _justEvaluated = false;
    notifyListeners();
  }

  Future<void> evaluateFinal({required String currentVaultPin}) async {
    final trimmed = _expression.trim();
    if (trimmed.isEmpty) return;

    if (trimmed == currentVaultPin) {
      clearAll();
      onVaultUnlocked?.call();
      return;
    }

    final result = MathEngine.evaluate(trimmed, isDegree: _isDegree);
    if (result == null) {
      _errorText = 'صيغة غير مكتملة';
      notifyListeners();
      return;
    }

    final formatted = NumberFormatter.formatResult(result);
    final rawCleanResult = formatted.replaceAll(',', '');

    final item = HistoryItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      expression: trimmed,
      result: formatted,
      timestamp: DateTime.now(),
    );

    _history.insert(0, item);
    _expression = rawCleanResult;
    _livePreview = '';
    _errorText = '';
    _justEvaluated = true;
    notifyListeners();

    await _storage.saveHistory(_history);
  }

  void restoreFromHistory(String value) {
    _errorText = '';
    _justEvaluated = false;
    _expression = value.replaceAll(',', '');
    _recalculateLive();
    notifyListeners();
  }

  Future<void> deleteHistoryItem(String id) async {
    _history.removeWhere((e) => e.id == id);
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await _storage.saveHistory(_history);
  }

  void _recalculateLive() {
    final preview = MathEngine.evaluateLive(_expression, isDegree: _isDegree);
    _livePreview = preview ?? '';
  }
}