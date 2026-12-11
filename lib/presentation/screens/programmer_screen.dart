import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/programmer_engine.dart';
import '../../providers/converter_provider.dart';
import '../widgets/calc_button.dart';

class ProgrammerScreen extends StatelessWidget {
  const ProgrammerScreen({super.key});

  bool _isDigitEnabled(String digit, NumberBase base) {
    return int.tryParse(digit, radix: base.radix) != null;
  }

  @override
  Widget build(BuildContext context) {
    final prog = context.watch<ConverterProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Column(
          children: [
            // بطاقة عرض الأنظمة العددية الأربعة (ارتفاع ثابت يمنع الاهتزاز)
            SizedBox(
              height: 224,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius:
                      BorderRadius.circular(AppConstants.cardBorderRadius),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.06)
                        : Colors.black.withValues(alpha: 0.07),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (prog.pendingBitwiseOp != null)
                      SizedBox(
                        height: 20,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'العملية المعلّقة: ${prog.pendingBitwiseOp}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                      ),
                    ...NumberBase.values.map((base) {
                      final isSelected = prog.activeBase == base;
                      final valueStr = prog.formattedForBase(base);
                      return InkWell(
                        onTap: () => prog.setActiveBase(base),
                        onLongPress: () {
                          Clipboard.setData(
                            ClipboardData(text: valueStr.replaceAll(' ', '')),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تم نسخ قيمة ${base.label}'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 42,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primary.withValues(alpha: 0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primary.withValues(alpha: 0.55)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 42,
                                child: Text(
                                  base.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? primary
                                        : (isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    reverse: true,
                                    child: Text(
                                      valueStr,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: base == NumberBase.bin
                                            ? 14
                                            : 17,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? primary
                                            : (isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.lightTextPrimary),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // شريط البوابات المنطقية Bitwise
            SizedBox(
              height: 38,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    _bitwiseBtn(prog, 'AND'),
                    _gap(),
                    _bitwiseBtn(prog, 'OR'),
                    _gap(),
                    _bitwiseBtn(prog, 'XOR'),
                    _gap(),
                    Expanded(
                      child: CalcButton(
                        label: 'NOT',
                        type: CalcButtonType.operator,
                        isCompact: true,
                        onTap: prog.applyProgNot,
                      ),
                    ),
                    _gap(),
                    _bitwiseBtn(prog, 'SHL'),
                    _gap(),
                    _bitwiseBtn(prog, 'SHR'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // لوحة المفاتيح السداسية عشرية HEX + DEC
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _hexKey(prog, 'A'),
                          _gap(),
                          _hexKey(prog, 'B'),
                          _gap(),
                          _hexKey(prog, 'C'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              label: 'AC',
                              type: CalcButtonType.action,
                              onTap: prog.clearProg,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _hexKey(prog, 'D'),
                          _gap(),
                          _hexKey(prog, 'E'),
                          _gap(),
                          _hexKey(prog, 'F'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              icon: Icons.backspace_outlined,
                              type: CalcButtonType.operator,
                              onTap: prog.backspaceProg,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _hexKey(prog, '7'),
                          _gap(),
                          _hexKey(prog, '8'),
                          _gap(),
                          _hexKey(prog, '9'),
                          _gap(),
                          _bitwiseBtn(prog, 'NAND'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _hexKey(prog, '4'),
                          _gap(),
                          _hexKey(prog, '5'),
                          _gap(),
                          _hexKey(prog, '6'),
                          _gap(),
                          _bitwiseBtn(prog, 'NOR'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _hexKey(prog, '1'),
                          _gap(),
                          _hexKey(prog, '2'),
                          _gap(),
                          _hexKey(prog, '3'),
                          _gap(),
                          _hexKey(prog, '0'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              label: '=',
                              type: CalcButtonType.equals,
                              onTap: prog.evaluateProgBitwise,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gap() => const SizedBox(width: 8);

  Widget _bitwiseBtn(ConverterProvider prog, String op) {
    return Expanded(
      child: CalcButton(
        label: op,
        type: CalcButtonType.operator,
        isCompact: true,
        onTap: () => prog.setProgBitwiseOp(op),
      ),
    );
  }

  Widget _hexKey(ConverterProvider prog, String digit) {
    final enabled = _isDigitEnabled(digit, prog.activeBase);
    return Expanded(
      child: Opacity(
        opacity: enabled ? 1.0 : 0.28,
        child: IgnorePointer(
          ignoring: !enabled,
          child: CalcButton(
            label: digit,
            type: CalcButtonType.number,
            onTap: () => prog.appendProgDigit(digit),
          ),
        ),
      ),
    );
  }
}