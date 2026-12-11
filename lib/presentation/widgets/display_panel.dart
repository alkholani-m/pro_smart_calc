import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class DisplayPanel extends StatelessWidget {
  final String expression;
  final String livePreview;
  final String errorText;
  final bool isDegree;
  final bool isScientificExpanded;
  final bool isReceiptMode;
  final String receiptTotalText;
  final VoidCallback onToggleAngle;
  final VoidCallback onToggleScientific;
  final VoidCallback onToggleReceipt;
  final VoidCallback onOpenHistory;

  const DisplayPanel({
    super.key,
    required this.expression,
    required this.livePreview,
    required this.errorText,
    required this.isDegree,
    required this.isScientificExpanded,
    required this.isReceiptMode,
    required this.receiptTotalText,
    required this.onToggleAngle,
    required this.onToggleScientific,
    required this.onToggleReceipt,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    final mainValue = isReceiptMode
        ? receiptTotalText
        : (expression.isEmpty ? '0' : expression);

    return SizedBox(
      height: isReceiptMode ? 148.0 : AppConstants.displayPanelHeight,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.07),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // شريط علوي ثابت الارتفاع لأزرار التبديل والسجل
            SizedBox(
              height: AppConstants.statusChipHeight,
              child: Row(
                children: [
                  if (!isReceiptMode) ...[
                    _ChipAction(
                      label: isDegree ? 'DEG' : 'RAD',
                      isActive: true,
                      activeColor: primary,
                      onTap: onToggleAngle,
                    ),
                    const SizedBox(width: 6),
                    _ChipAction(
                      label: 'علمي',
                      icon: Icons.functions_rounded,
                      isActive: isScientificExpanded,
                      activeColor: primary,
                      onTap: onToggleScientific,
                    ),
                    const SizedBox(width: 6),
                  ],
                  _ChipAction(
                    label: 'مفكرة الفواتير',
                    icon: Icons.receipt_long_rounded,
                    isActive: isReceiptMode,
                    activeColor: primary,
                    onTap: onToggleReceipt,
                  ),
                  const Spacer(),
                  if (!isReceiptMode)
                    IconButton(
                      onPressed: onOpenHistory,
                      tooltip: 'سجل العمليات',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      icon: Icon(
                        Icons.history_rounded,
                        size: 20,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                ],
              ),
            ),

            // منطقة العرض الرئيسي (تعبير الحاسبة أو إجمالي الفاتورة)
            SizedBox(
              height: isReceiptMode ? 68 : 76,
              child: Row(
                children: [
                  if (isReceiptMode)
                    Text(
                      'الإجمالي الصافي:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: GestureDetector(
                          onLongPress: () {
                            Clipboard.setData(ClipboardData(text: mainValue));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم النسخ إلى الحافظة'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              mainValue,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: mainValue.length > 14 ? 28 : 38,
                                fontWeight: FontWeight.w800,
                                color: isReceiptMode
                                    ? primary
                                    : (expression.isEmpty
                                        ? (isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary)
                                        : (isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // سطر المعاينة الحية (يظهر في وضع الحاسبة فقط)
            if (!isReceiptMode)
              SizedBox(
                height: 34,
                child: Row(
                  children: [
                    if (livePreview.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: livePreview));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم نسخ النتيجة'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 30,
                        ),
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: primary,
                        ),
                      ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              errorText.isNotEmpty
                                  ? errorText
                                  : (livePreview.isNotEmpty
                                      ? '= $livePreview'
                                      : ''),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: errorText.isNotEmpty
                                    ? AppColors.danger
                                    : primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChipAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _ChipAction({
    required this.label,
    this.icon,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.16)
              : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? activeColor.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isActive
                    ? activeColor
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isActive
                    ? activeColor
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}