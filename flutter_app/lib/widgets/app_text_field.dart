import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

class AppTextField extends StatelessWidget {
  final String? label;
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int? maxLines;
  final TextCapitalization textCapitalization;
  final TextStyle? style;
  final String? Function(String?)? validator;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    this.label,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.validator,
    this.enabled = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveLabel = label?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (effectiveLabel != null && effectiveLabel.isNotEmpty) ...[
          Text(effectiveLabel, style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLength: maxLength,
          maxLines: obscureText ? 1 : maxLines,
          textCapitalization: textCapitalization,
          enabled: enabled,
          validator: validator,
          onChanged: onChanged,
          style: style ?? AppTextStyles.bodyMedium,
          decoration: InputDecoration(hintText: hintText, counterText: ''),
        ),
      ],
    );
  }
}
