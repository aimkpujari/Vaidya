import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

/// Numeric clinical input field with clear unit badge or inline unit switcher.
class ClinicalInputField extends StatelessWidget {
  const ClinicalInputField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.unit,
    this.unitOptions,
    this.selectedUnit,
    this.onUnitChanged,
    this.required = true,
    this.allowDecimal = true,
    this.exampleHint,
    this.helperText,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? unit;
  final List<String>? unitOptions;
  final String? selectedUnit;
  final ValueChanged<String>? onUnitChanged;
  final bool required;
  final bool allowDecimal;
  final String? exampleHint;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget? unitSuffix;
    if (unitOptions != null && unitOptions!.isNotEmpty) {
      unitSuffix = DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedUnit ?? unitOptions!.first,
          isDense: true,
          borderRadius: BorderRadius.circular(8),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.medicalTealDark : AppColors.primaryNavy,
          ),
          items: unitOptions!
              .map(
                (u) => DropdownMenuItem<String>(
                  value: u,
                  child: Text(u),
                ),
              )
              .toList(growable: false),
          onChanged: (val) {
            if (val != null) onUnitChanged?.call(val);
          },
        ),
      );
    } else if (unit != null && unit!.isNotEmpty) {
      unitSuffix = Text(
        unit!,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: label,
                  style: theme.textTheme.labelLarge,
                  children: required
                      ? const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ]
                      : [
                          TextSpan(
                            text: ' (Optional)',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: TextInputType.numberWithOptions(
            decimal: allowDecimal,
            signed: false,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
            ),
          ],
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          decoration: InputDecoration(
            hintText: exampleHint,
            errorText: errorText,
            helperText: helperText,
            helperMaxLines: 2,
            suffixIcon: unitSuffix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surfaceSubtleDark
                                : AppColors.surfaceSubtleLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          child: unitSuffix,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
