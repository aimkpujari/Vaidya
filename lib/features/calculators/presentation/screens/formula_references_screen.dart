import 'package:flutter/material.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../domain/calculator_registry.dart';

class FormulaReferencesScreen extends StatefulWidget {
  const FormulaReferencesScreen({super.key});

  @override
  State<FormulaReferencesScreen> createState() =>
      _FormulaReferencesScreenState();
}

class _FormulaReferencesScreenState extends State<FormulaReferencesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = CalculatorRegistry.search(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('Formula References')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clinical Formula Registry v${ClinicalConstants.registryVersion}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Filter references by calculator or citation...',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final calc = items[index];
                final ref = calc.formulaReference;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${calc.number}. ${calc.name}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            Text(
                              'v${ref.version}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ref.formulaName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ref.equationDisplay,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Source: ${ref.citation}',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (ref.limitations.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          ...ref.limitations.map(
                            (l) => Text(
                              '• $l',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
