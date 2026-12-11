import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/calculator_provider.dart';
import '../../providers/settings_provider.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_panel.dart';
import '../widgets/history_bottom_sheet.dart';
import '../widgets/receipt_panel.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  void _openHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const HistoryBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calc = context.read<CalculatorProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Column(
          children: [
            // شاشة العرض تستمع للتغييرات الحية فقط لمنع أي وميض في الأزرار
            Consumer<CalculatorProvider>(
              builder: (context, state, _) {
                return DisplayPanel(
                  expression: state.expression,
                  livePreview: state.livePreview,
                  errorText: state.errorText,
                  isDegree: state.isDegree,
                  isScientificExpanded: state.isScientificExpanded,
                  isReceiptMode: state.isReceiptMode,
                  receiptTotalText: state.receiptTotalFormatted,
                  onToggleAngle: state.toggleAngleUnit,
                  onToggleScientific: state.toggleScientificPanel,
                  onToggleReceipt: state.toggleReceiptMode,
                  onOpenHistory: () => _openHistorySheet(context),
                );
              },
            ),
            const SizedBox(height: 12),

            // التبديل بين وضع مفكرة الفواتير ووضع الحاسبة القياسية/العلمية
            Expanded(
              child: Selector<CalculatorProvider, bool>(
                selector: (_, p) => p.isReceiptMode,
                builder: (context, isReceipt, _) {
                  if (isReceipt) {
                    return const ReceiptPanel();
                  }

                  return Column(
                    children: [
                      Selector<CalculatorProvider, bool>(
                        selector: (_, p) => p.isScientificExpanded,
                        builder: (context, isExpanded, _) {
                          return AnimatedSize(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            child: isExpanded
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: SizedBox(
                                      height: 132,
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                _sciBtn(calc, 'sin', 'sin('),
                                                _gap(),
                                                _sciBtn(calc, 'cos', 'cos('),
                                                _gap(),
                                                _sciBtn(calc, 'tan', 'tan('),
                                                _gap(),
                                                _sciBtn(calc, 'log', 'log('),
                                                _gap(),
                                                _sciBtn(calc, 'ln', 'ln('),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                _sciBtn(calc, '√', '√('),
                                                _gap(),
                                                _sciBtn(calc, 'xʸ', '^'),
                                                _gap(),
                                                _sciBtn(calc, 'x²', '^2'),
                                                _gap(),
                                                _sciBtn(calc, '1/x', '^(-1)'),
                                                _gap(),
                                                _sciBtn(calc, 'n!', '!'),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                _sciBtn(calc, 'π', 'π'),
                                                _gap(),
                                                _sciBtn(calc, 'e', 'e'),
                                                _gap(),
                                                _sciBtn(calc, '(', '('),
                                                _gap(),
                                                _sciBtn(calc, ')', ')'),
                                                _gap(),
                                                _sciBtn(calc, 'EXP', '×10^'),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          );
                        },
                      ),

                      // لوحة المفاتيح الأساسية
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Column(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: CalcButton(
                                        label: 'AC',
                                        type: CalcButtonType.action,
                                        onTap: calc.clearAll,
                                      ),
                                    ),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '( )',
                                        type: CalcButtonType.operator,
                                        onTap: calc.appendParenthesis,
                                      ),
                                    ),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '%',
                                        type: CalcButtonType.operator,
                                        onTap: () => calc.appendToken('%'),
                                      ),
                                    ),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '÷',
                                        type: CalcButtonType.operator,
                                        fontSize: 25,
                                        onTap: () => calc.appendToken('÷'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppConstants.buttonSpacing),
                              Expanded(
                                child: Row(
                                  children: [
                                    _numBtn(calc, '7'),
                                    _gap(),
                                    _numBtn(calc, '8'),
                                    _gap(),
                                    _numBtn(calc, '9'),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '×',
                                        type: CalcButtonType.operator,
                                        fontSize: 24,
                                        onTap: () => calc.appendToken('×'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppConstants.buttonSpacing),
                              Expanded(
                                child: Row(
                                  children: [
                                    _numBtn(calc, '4'),
                                    _gap(),
                                    _numBtn(calc, '5'),
                                    _gap(),
                                    _numBtn(calc, '6'),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '−',
                                        type: CalcButtonType.operator,
                                        fontSize: 25,
                                        onTap: () => calc.appendToken('−'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppConstants.buttonSpacing),
                              Expanded(
                                child: Row(
                                  children: [
                                    _numBtn(calc, '1'),
                                    _gap(),
                                    _numBtn(calc, '2'),
                                    _gap(),
                                    _numBtn(calc, '3'),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '+',
                                        type: CalcButtonType.operator,
                                        fontSize: 24,
                                        onTap: () => calc.appendToken('+'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppConstants.buttonSpacing),
                              Expanded(
                                child: Row(
                                  children: [
                                    _numBtn(calc, '0'),
                                    _gap(),
                                    _numBtn(calc, '.'),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        icon: Icons.backspace_outlined,
                                        type: CalcButtonType.number,
                                        onTap: calc.deleteLast,
                                        onLongPress: calc.clearAll,
                                      ),
                                    ),
                                    _gap(),
                                    Expanded(
                                      child: CalcButton(
                                        label: '=',
                                        type: CalcButtonType.equals,
                                        fontSize: 26,
                                        onTap: () => calc.evaluateFinal(
                                          currentVaultPin: context
                                              .read<SettingsProvider>()
                                              .vaultPin,
                                        ),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gap() => const SizedBox(width: AppConstants.buttonSpacing);

  Widget _numBtn(CalculatorProvider calc, String digit) {
    return Expanded(
      child: CalcButton(
        label: digit,
        type: CalcButtonType.number,
        onTap: () => calc.appendToken(digit),
      ),
    );
  }

  Widget _sciBtn(CalculatorProvider calc, String label, String token) {
    return Expanded(
      child: CalcButton(
        label: label,
        type: CalcButtonType.scientific,
        isCompact: true,
        onTap: () => calc.appendToken(token),
      ),
    );
  }
}