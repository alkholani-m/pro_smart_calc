import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/unit_converter_engine.dart';
import '../../providers/converter_provider.dart';
import '../widgets/calc_button.dart';

class ConverterScreen extends StatelessWidget {
  const ConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final conv = context.watch<ConverterProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final category = conv.currentCategory;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Column(
          children: [
            // شريط اختيار فئة الوحدة (ارتفاع ثابت 42 لمنع الاهتزاز)
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: UnitConverterEngine.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = UnitConverterEngine.categories[idx];
                  final selected = idx == conv.selectedCategoryIndex;
                  return ChoiceChip(
                    label: Text(cat.nameAr),
                    selected: selected,
                    selectedColor: primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: selected
                          ? primary
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    onSelected: (_) => conv.selectUnitCategory(idx),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // بطاقة الإدخال (من)
            _UnitBox(
              title: 'من الوحدة',
              valueText: conv.unitInputRaw,
              selectedUnit: conv.fromUnit,
              units: category.units,
              isSource: true,
              onUnitChanged: (u) {
                if (u != null) conv.setFromUnit(u);
              },
            ),

            // زر التبديل السريع بين الوحدتين
            SizedBox(
              height: 44,
              child: Center(
                child: IconButton.filledTonal(
                  onPressed: conv.swapUnits,
                  icon: Icon(Icons.swap_vert_rounded, color: primary, size: 21),
                  tooltip: 'تبديل الوحدتين',
                ),
              ),
            ),

            // بطاقة النتيجة (إلى)
            _UnitBox(
              title: 'إلى الوحدة',
              valueText: conv.unitConvertedFormatted,
              selectedUnit: conv.toUnit,
              units: category.units,
              isSource: false,
              onUnitChanged: (u) {
                if (u != null) conv.setToUnit(u);
              },
            ),

            const SizedBox(height: 14),

            // لوحة أرقام سريعة لمحول الوحدات
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          _digitBtn(conv, '7'),
                          _gap(),
                          _digitBtn(conv, '8'),
                          _gap(),
                          _digitBtn(conv, '9'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              label: 'C',
                              type: CalcButtonType.action,
                              onTap: conv.clearUnitInput,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _digitBtn(conv, '4'),
                          _gap(),
                          _digitBtn(conv, '5'),
                          _gap(),
                          _digitBtn(conv, '6'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              icon: Icons.backspace_outlined,
                              type: CalcButtonType.operator,
                              onTap: conv.backspaceUnitInput,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          _digitBtn(conv, '1'),
                          _gap(),
                          _digitBtn(conv, '2'),
                          _gap(),
                          _digitBtn(conv, '3'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              label: '+/-',
                              type: CalcButtonType.operator,
                              fontSize: 17,
                              onTap: () => conv.appendUnitDigit('+/-'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: CalcButton(
                              label: '0',
                              type: CalcButtonType.number,
                              onTap: () => conv.appendUnitDigit('0'),
                            ),
                          ),
                          _gap(),
                          _digitBtn(conv, '.'),
                          _gap(),
                          Expanded(
                            child: CalcButton(
                              icon: Icons.copy_rounded,
                              type: CalcButtonType.equals,
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text: conv.unitConvertedFormatted,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ القيمة المحوّلة'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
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

  Widget _digitBtn(ConverterProvider conv, String char) {
    return Expanded(
      child: CalcButton(
        label: char,
        type: CalcButtonType.number,
        onTap: () => conv.appendUnitDigit(char),
      ),
    );
  }
}

class _UnitBox extends StatelessWidget {
  final String title;
  final String valueText;
  final UnitItem selectedUnit;
  final List<UnitItem> units;
  final bool isSource;
  final ValueChanged<UnitItem?> onUnitChanged;

  const _UnitBox({
    required this.title,
    required this.valueText,
    required this.selectedUnit,
    required this.units,
    required this.isSource,
    required this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return SizedBox(
      height: 102,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(
            color: isSource
                ? primary.withValues(alpha: 0.45)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.07)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 32,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<UnitItem>(
                      value: selectedUnit,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: primary,
                      ),
                      items: units.map((u) {
                        return DropdownMenuItem<UnitItem>(
                          value: u,
                          child: Text(
                            '${u.nameAr} (${u.symbol})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: onUnitChanged,
                    ),
                  ),
                ),
              ],
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Text(
                  valueText,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: isSource
                        ? (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary)
                        : primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}