import 'package:flutter/material.dart';
import '../core/utils/number_formatter.dart';
import '../logic/programmer_engine.dart';
import '../logic/unit_converter_engine.dart';

class ConverterProvider extends ChangeNotifier {
  // --- حالة محول الوحدات ---
  int _selectedCategoryIndex = 0;
  late UnitItem _fromUnit;
  late UnitItem _toUnit;
  String _unitInputRaw = '1';

  // --- حالة حاسبة المبرمجين ---
  NumberBase _activeBase = NumberBase.dec;
  String _progInputRaw = '0';
  int? _pendingOperand;
  String? _pendingBitwiseOp;
  bool _resetProgOnNextDigit = false;

  ConverterProvider() {
    final initialCat = UnitConverterEngine.categories[0];
    _fromUnit = initialCat.units[0];
    _toUnit = initialCat.units[1];
  }

  // Getters محول الوحدات
  int get selectedCategoryIndex => _selectedCategoryIndex;
  UnitCategory get currentCategory =>
      UnitConverterEngine.categories[_selectedCategoryIndex];
  UnitItem get fromUnit => _fromUnit;
  UnitItem get toUnit => _toUnit;
  String get unitInputRaw => _unitInputRaw;

  String get unitConvertedFormatted {
    final val = double.tryParse(_unitInputRaw) ?? 0.0;
    final res = UnitConverterEngine.convert(
      categoryId: currentCategory.id,
      from: _fromUnit,
      to: _toUnit,
      value: val,
    );
    return NumberFormatter.formatResult(res);
  }

  void selectUnitCategory(int index) {
    if (index < 0 || index >= UnitConverterEngine.categories.length) return;
    _selectedCategoryIndex = index;
    final cat = currentCategory;
    _fromUnit = cat.units[0];
    _toUnit = cat.units.length > 1 ? cat.units[1] : cat.units[0];
    notifyListeners();
  }

  void setFromUnit(UnitItem unit) {
    _fromUnit = unit;
    notifyListeners();
  }

  void setToUnit(UnitItem unit) {
    _toUnit = unit;
    notifyListeners();
  }

  void swapUnits() {
    final temp = _fromUnit;
    _fromUnit = _toUnit;
    _toUnit = temp;
    notifyListeners();
  }

  void appendUnitDigit(String char) {
    if (char == '.') {
      if (_unitInputRaw.contains('.')) return;
      _unitInputRaw = _unitInputRaw.isEmpty ? '0.' : '$_unitInputRaw.';
      notifyListeners();
      return;
    }
    if (char == '+/-') {
      if (_unitInputRaw.startsWith('-')) {
        _unitInputRaw = _unitInputRaw.substring(1);
      } else if (_unitInputRaw != '0') {
        _unitInputRaw = '-$_unitInputRaw';
      }
      notifyListeners();
      return;
    }
    if (_unitInputRaw == '0') {
      _unitInputRaw = char;
    } else if (_unitInputRaw.length < 15) {
      _unitInputRaw += char;
    }
    notifyListeners();
  }

  void backspaceUnitInput() {
    if (_unitInputRaw.length <= 1 ||
        (_unitInputRaw.length == 2 && _unitInputRaw.startsWith('-'))) {
      _unitInputRaw = '0';
    } else {
      _unitInputRaw = _unitInputRaw.substring(0, _unitInputRaw.length - 1);
    }
    notifyListeners();
  }

  void clearUnitInput() {
    _unitInputRaw = '0';
    notifyListeners();
  }

  // Getters حاسبة المبرمجين
  NumberBase get activeBase => _activeBase;
  String get progInputRaw => _progInputRaw;
  String? get pendingBitwiseOp => _pendingBitwiseOp;

  int get currentProgValue =>
      ProgrammerEngine.parseInput(_progInputRaw, _activeBase) ?? 0;

  String formattedForBase(NumberBase base) {
    return ProgrammerEngine.formatToBase(currentProgValue, base);
  }

  void setActiveBase(NumberBase newBase) {
    final val = currentProgValue;
    _activeBase = newBase;
    _progInputRaw =
        val == 0 ? '0' : val.toRadixString(newBase.radix).toUpperCase();
    _resetProgOnNextDigit = false;
    notifyListeners();
  }

  void appendProgDigit(String digit) {
    final upper = digit.toUpperCase();
    final parsedCheck = int.tryParse(upper, radix: _activeBase.radix);
    if (parsedCheck == null) return;

    if (_resetProgOnNextDigit || _progInputRaw == '0') {
      _progInputRaw = upper;
      _resetProgOnNextDigit = false;
    } else {
      final candidate = '$_progInputRaw$upper';
      if (ProgrammerEngine.parseInput(candidate, _activeBase) != null) {
        _progInputRaw = candidate;
      }
    }
    notifyListeners();
  }

  void backspaceProg() {
    if (_progInputRaw.length <= 1) {
      _progInputRaw = '0';
    } else {
      _progInputRaw = _progInputRaw.substring(0, _progInputRaw.length - 1);
    }
    notifyListeners();
  }

  void clearProg() {
    _progInputRaw = '0';
    _pendingOperand = null;
    _pendingBitwiseOp = null;
    _resetProgOnNextDigit = false;
    notifyListeners();
  }

  void applyProgNot() {
    final inverted = ProgrammerEngine.bitwiseNot(currentProgValue);
    _progInputRaw = inverted.toRadixString(_activeBase.radix).toUpperCase();
    _resetProgOnNextDigit = true;
    notifyListeners();
  }

  void setProgBitwiseOp(String op) {
    if (_pendingOperand != null &&
        _pendingBitwiseOp != null &&
        !_resetProgOnNextDigit) {
      evaluateProgBitwise();
    }
    _pendingOperand = currentProgValue;
    _pendingBitwiseOp = op;
    _resetProgOnNextDigit = true;
    notifyListeners();
  }

  void evaluateProgBitwise() {
    if (_pendingOperand == null || _pendingBitwiseOp == null) return;
    final res = ProgrammerEngine.applyBitwiseOp(
      a: _pendingOperand!,
      b: currentProgValue,
      op: _pendingBitwiseOp!,
    );
    _progInputRaw = res.toRadixString(_activeBase.radix).toUpperCase();
    _pendingOperand = null;
    _pendingBitwiseOp = null;
    _resetProgOnNextDigit = true;
    notifyListeners();
  }
}