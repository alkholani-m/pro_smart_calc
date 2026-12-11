import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/sound_fx.dart';

enum CalcButtonType {
  number,
  operator,
  scientific,
  action,
  equals,
}

class CalcButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final CalcButtonType type;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double fontSize;
  final bool isCompact;

  const CalcButton({
    super.key,
    this.label,
    this.icon,
    this.type = CalcButtonType.number,
    required this.onTap,
    this.onLongPress,
    this.fontSize = 21,
    this.isCompact = false,
  }) : assert(label != null || icon != null);

  KeySoundType _resolveSound() {
    switch (type) {
      case CalcButtonType.number:
        return KeySoundType.digit;
      case CalcButtonType.operator:
      case CalcButtonType.scientific:
        return KeySoundType.operator;
      case CalcButtonType.action:
        return KeySoundType.clear;
      case CalcButtonType.equals:
        return KeySoundType.equals;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final radius = BorderRadius.circular(
      isCompact ? 12 : AppConstants.buttonBorderRadius,
    );

    Color bgColor;
    Color fgColor;

    switch (type) {
      case CalcButtonType.number:
        bgColor = isDark
            ? AppColors.darkButtonNumber
            : AppColors.lightButtonNumber;
        fgColor = isDark
            ? AppColors.darkTextPrimary
            : AppColors.lightTextPrimary;
        break;
      case CalcButtonType.operator:
        bgColor = isDark
            ? AppColors.darkButtonOperator
            : AppColors.lightButtonOperator;
        fgColor = primary;
        break;
      case CalcButtonType.scientific:
        bgColor = isDark
            ? AppColors.darkSurface
            : AppColors.lightCard.withValues(alpha: 0.75);
        fgColor = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        break;
      case CalcButtonType.action:
        bgColor = AppColors.danger.withValues(alpha: isDark ? 0.16 : 0.12);
        fgColor = AppColors.danger;
        break;
      case CalcButtonType.equals:
        bgColor = primary;
        fgColor = theme.colorScheme.onPrimary;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            SoundFx.play(_resolveSound());
            onTap();
          },
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  SoundFx.play(KeySoundType.clear);
                  onLongPress!();
                },
          borderRadius: radius,
          splashColor: fgColor.withValues(alpha: 0.14),
          highlightColor: fgColor.withValues(alpha: 0.06),
          child: Center(
            child: icon != null
                ? Icon(icon, color: fgColor, size: isCompact ? 18 : 22)
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        label!,
                        maxLines: 1,
                        style: TextStyle(
                          color: fgColor,
                          fontSize: isCompact ? 14 : fontSize,
                          fontWeight: type == CalcButtonType.equals ||
                                  type == CalcButtonType.operator
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}