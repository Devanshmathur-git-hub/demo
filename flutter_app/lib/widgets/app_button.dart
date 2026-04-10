import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ButtonVariant { primary, outline, hero, accent, ghost }

enum AppButtonVariant { primary, outline, hero, accent, ghost }

enum ButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String text;
  final Object? icon;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isFullWidth;
  final bool isDisabled;
  final VoidCallback? onPressed;

  AppButton({
    super.key,
    String? text,
    String? label,
    this.icon,
    Object? variant,
    this.size = ButtonSize.medium,
    this.isFullWidth = false,
    this.isDisabled = false,
    required this.onPressed,
  })  : text = (text ?? label ?? ''),
        variant = variant is ButtonVariant
            ? variant
            : variant is AppButtonVariant
                ? ButtonVariant.values[variant.index]
                : ButtonVariant.primary {
    assert((text ?? label) != null && (text ?? label)!.isNotEmpty,
        'Provide either text or label');
  }

  @override
  Widget build(BuildContext context) {
    final height = size == ButtonSize.small
        ? 36.0
        : size == ButtonSize.large
            ? 56.0
            : 48.0;
    final padding = size == ButtonSize.small
        ? const EdgeInsets.symmetric(horizontal: 12)
        : const EdgeInsets.symmetric(horizontal: 24);
    final textStyle = size == ButtonSize.small
        ? AppTextStyles.buttonSmall
        : AppTextStyles.buttonLarge;

    Color bgColor, fgColor;
    Border? border;

    switch (variant) {
      case ButtonVariant.outline:
        bgColor = Colors.transparent;
        fgColor = AppColors.primary;
        border = Border.all(color: AppColors.primary, width: 2);
        break;
      case ButtonVariant.hero:
        bgColor = AppColors.accent;
        fgColor = AppColors.accentForeground;
        break;
      case ButtonVariant.accent:
        bgColor = AppColors.accent;
        fgColor = AppColors.accentForeground;
        break;
      case ButtonVariant.ghost:
        bgColor = Colors.transparent;
        fgColor = AppColors.foreground;
        break;
      default:
        bgColor = AppColors.primary;
        fgColor = AppColors.primaryForeground;
    }

    final effectiveDisabled = isDisabled || onPressed == null;

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: Material(
        color: effectiveDisabled ? bgColor.withOpacity(0.5) : bgColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: effectiveDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12), border: border),
            child: Row(
              mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  if (icon is IconData)
                    Icon(icon as IconData,
                        size: 18,
                        color: effectiveDisabled
                            ? fgColor.withOpacity(0.5)
                            : fgColor)
                  else
                    Text('$icon', style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                ],
                Text(text,
                    style: textStyle.copyWith(
                        color: effectiveDisabled
                            ? fgColor.withOpacity(0.5)
                            : fgColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
