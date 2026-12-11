import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/calculator_provider.dart';

class _QuickPreset {
  final String label;
  final bool isAdd;

  const _QuickPreset(this.label, this.isAdd);
}

class ReceiptPanel extends StatefulWidget {
  const ReceiptPanel({super.key});

  @override
  State<ReceiptPanel> createState() => _ReceiptPanelState();
}

class _ReceiptPanelState extends State<ReceiptPanel> {
  final Map<String, TextEditingController> _descControllers = {};
  final Map<String, TextEditingController> _amtControllers = {};

  static const List<_QuickPreset> _quickPresets = [
    _QuickPreset('قهوة', true),
    _QuickPreset('غداء', true),
    _QuickPreset('مواصلات', true),
    _QuickPreset('بقالة', true),
    _QuickPreset('فاتورة', true),
    _QuickPreset('خصم', false),
  ];

  @override
  void dispose() {
    for (final c in _descControllers.values) {
      c.dispose();
    }
    for (final c in _amtControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _getDescController(ReceiptEntry entry) {
    final ctrl = _descControllers.putIfAbsent(
      entry.id,
      () => TextEditingController(text: entry.description),
    );
    if (ctrl.text != entry.description) {
      ctrl.text = entry.description;
      ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    }
    return ctrl;
  }

  TextEditingController _getAmtController(ReceiptEntry entry) {
    return _amtControllers.putIfAbsent(
      entry.id,
      () => TextEditingController(
        text: entry.amount == 0 ? '' : entry.amount.toString(),
      ),
    );
  }

  void _shareOrCopyReceipt(BuildContext context, CalculatorProvider calc) {
    final text = calc.buildFormattedReceiptText();
    Clipboard.setData(ClipboardData(text: text));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مشاركة الفاتورة المنسقة'),
        content: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(
            text,
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: text));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content:
                      Text('تم نسخ الفاتورة جاهزة للصق في واتساب أو الرسائل'),
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('نسخ للمشاركة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // شريط الملء السريع (ارتفاع ثابت 38 لمنع الاهتزاز)
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _quickPresets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, idx) {
              final preset = _quickPresets[idx];
              return ActionChip(
                avatar: Icon(
                  preset.isAdd ? Icons.add_rounded : Icons.remove_rounded,
                  size: 15,
                  color: preset.isAdd ? primary : AppColors.danger,
                ),
                label: Text(
                  preset.label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor:
                    isDark ? AppColors.darkSurface : AppColors.lightSurface,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  calc.applyQuickFillToEmptyOrNew(
                    preset.label,
                    isAddition: preset.isAdd,
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // ترويسة الجدول ذي العمودين
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.14),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: const Row(
            children: [
              Expanded(
                flex: 5,
                child: Text(
                  'البيان / الوصف',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: Text(
                  'المبلغ والعملية',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
              SizedBox(width: 30),
            ],
          ),
        ),

        // قائمة أسطر الفاتورة
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(AppConstants.cardBorderRadius),
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.07),
              ),
            ),
            child: ListView.separated(
              padding: const EdgeInsets.all(10),
              itemCount: calc.receiptEntries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final entry = calc.receiptEntries[idx];
                final descCtrl = _getDescController(entry);
                final amtCtrl = _getAmtController(entry);

                return Row(
                  children: [
                    // عمود الوصف
                    Expanded(
                      flex: 5,
                      child: SizedBox(
                        height: 44,
                        child: TextField(
                          controller: descCtrl,
                          onChanged: (val) =>
                              calc.updateReceiptDescription(entry.id, val),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: 'اسم البند...',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? AppColors.darkCard
                                : AppColors.lightBackground,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // عمود المبلغ مع زر تبديل (+ / -)
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 44,
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                calc.toggleReceiptSign(entry.id);
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 34,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: entry.isAddition
                                      ? primary.withValues(alpha: 0.18)
                                      : AppColors.danger.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  entry.isAddition ? '+' : '−',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: entry.isAddition
                                        ? primary
                                        : AppColors.danger,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextField(
                                  controller: amtCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  onChanged: (val) =>
                                      calc.updateReceiptAmount(entry.id, val),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: entry.isAddition
                                        ? null
                                        : AppColors.danger,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? AppColors.darkCard
                                        : AppColors.lightBackground,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // زر حذف السطر
                    SizedBox(
                      width: 32,
                      height: 44,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          _descControllers.remove(entry.id)?.dispose();
                          _amtControllers.remove(entry.id)?.dispose();
                          calc.removeReceiptRow(entry.id);
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 10),

        // شريط الإجراءات السفلي (سطر جديد + مشاركة + مسح)
        SizedBox(
          height: 46,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: () => calc.addReceiptRow(),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text(
                    'سطر جديد',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: FilledButton.tonalIcon(
                  onPressed: () => _shareOrCopyReceipt(context, calc),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text(
                    'مشاركة الفاتورة',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 46,
                height: 46,
                child: IconButton.filledTonal(
                  onPressed: () {
                    for (final c in _descControllers.values) {
                      c.clear();
                    }
                    for (final c in _amtControllers.values) {
                      c.clear();
                    }
                    calc.clearReceipt();
                  },
                  tooltip: 'تفريغ الفاتورة',
                  icon: const Icon(
                    Icons.delete_sweep_outlined,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}