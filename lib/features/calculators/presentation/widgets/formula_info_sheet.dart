import 'package:flutter/material.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/calculator_definition.dart';

/// Displays authoritative formula metadata, citation, and clinical disclaimer.
Future<void> showFormulaInfoSheet(
  BuildContext context,
  CalculatorDefinition calculator,
) {
  final ref = calculator.formulaReference;
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, controller) {
          return ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Text(
                calculator.name,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Registry ID: ${ref.formulaId} · v${ref.version}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              _InfoSection(
                label: 'Formula & Equation',
                body: '${ref.formulaName}\n${ref.equationDisplay}',
                highlightBg: isDark
                    ? AppColors.surfaceSubtleDark
                    : AppColors.surfaceSubtleLight,
              ),
              const SizedBox(height: 12),
              _InfoSection(
                label: 'Authoritative Source',
                body: '${ref.sourceOrganization} (${ref.publicationYear})',
              ),
              const SizedBox(height: 12),
              _InfoSection(
                label: 'Primary Citation',
                body: ref.citation,
              ),
              if (ref.limitations.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Clinical Limitations', style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                ...ref.limitations.map(
                  (lim) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(
                          child: Text(lim, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.infoBgDark
                      : AppColors.infoBgLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Text(
                  ClinicalConstants.globalDisclaimer,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.label,
    required this.body,
    this.highlightBg,
  });

  final String label;
  final String body;
  final Color? highlightBg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: highlightBg != null
              ? const EdgeInsets.all(12)
              : EdgeInsets.zero,
          decoration: highlightBg != null
              ? BoxDecoration(
                  color: highlightBg,
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Text(body, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
