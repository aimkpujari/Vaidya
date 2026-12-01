import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../../../core/platform/share_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/local_storage_repository.dart';
import '../../domain/calculation_result.dart';
import '../../domain/calculator_definition.dart';
import '../../domain/calculator_registry.dart';
import '../providers/app_providers.dart';
import '../widgets/clinical_input_field.dart';
import '../widgets/formula_info_sheet.dart';
import '../widgets/result_panel.dart';

class CalculatorDetailScreen extends ConsumerStatefulWidget {
  const CalculatorDetailScreen({
    super.key,
    required this.calculatorId,
  });

  final String calculatorId;

  @override
  ConsumerState<CalculatorDetailScreen> createState() =>
      _CalculatorDetailScreenState();
}

class _CalculatorDetailScreenState
    extends ConsumerState<CalculatorDetailScreen> {
  CalculatorDefinition? _calc;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _selectedOptions = {};
  final Map<String, String> _selectedUnits = {};

  CalculationResult? _result;
  bool _hasSubmitted = false;
  String? _lastLoggedSignature;

  @override
  void initState() {
    super.initState();
    _calc = CalculatorRegistry.findById(widget.calculatorId);
    if (_calc != null) {
      _initFormState(_calc!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(recentCalculatorsProvider.notifier).recordOpened(_calc!.id);
      });
    }
  }

  void _initFormState(CalculatorDefinition calc) {
    final defaultUnitSystem = ref.read(settingsProvider).defaultUnitSystem;
    final preferSi = defaultUnitSystem == DefaultUnitSystem.si;

    for (final spec in calc.inputs) {
      if (spec.type == CalculatorInputType.number ||
          spec.type == CalculatorInputType.integer) {
        _controllers[spec.key] = TextEditingController();
      } else if (spec.defaultOptionValue != null) {
        _selectedOptions[spec.key] = spec.defaultOptionValue!;
      }

      if (spec.unitKey != null &&
          spec.unitOptions != null &&
          spec.unitOptions!.isNotEmpty) {
        String initialUnit = spec.unitOptions!.first;
        if (preferSi) {
          final siMatch = spec.unitOptions!.where(
            (u) =>
                u.contains('µmol/L') ||
                u.contains('mmol/L') ||
                u.contains('g/L') ||
                u.contains('10⁹/L'),
          );
          if (siMatch.isNotEmpty) {
            initialUnit = siMatch.first;
          }
        }
        _selectedUnits[spec.unitKey!] = initialUnit;
      }
    }

    // Apply SI default for FENa creatinine unit selector if preferred
    if (preferSi && _selectedOptions.containsKey('cr_unit')) {
      _selectedOptions['cr_unit'] = 'µmol/L';
    }
  }

  @override
  void dispose() {
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  bool _isVisible(CalculatorInputSpec spec) {
    if (spec.visibleWhenKey == null || spec.visibleWhenValues == null) {
      return true;
    }
    final current = _selectedOptions[spec.visibleWhenKey!];
    return spec.visibleWhenValues!.contains(current);
  }

  Map<String, dynamic> _collectInputs() {
    final map = <String, dynamic>{};
    for (final entry in _controllers.entries) {
      map[entry.key] = entry.value.text.trim();
    }
    for (final entry in _selectedOptions.entries) {
      map[entry.key] = entry.value;
    }
    for (final entry in _selectedUnits.entries) {
      map[entry.key] = entry.value;
    }
    return map;
  }

  bool _allVisibleRequiredInputsPresent(CalculatorDefinition calc) {
    for (final spec in calc.inputs) {
      if (!_isVisible(spec)) continue;
      if (!spec.required) continue;
      if (spec.type == CalculatorInputType.number ||
          spec.type == CalculatorInputType.integer) {
        final text = _controllers[spec.key]?.text.trim() ?? '';
        if (text.isEmpty) return false;
      } else if (spec.type == CalculatorInputType.date ||
          spec.type == CalculatorInputType.segmented ||
          spec.type == CalculatorInputType.dropdown) {
        final selected = _selectedOptions[spec.key]?.trim() ?? '';
        if (selected.isEmpty) return false;
      }
    }
    // Special guard for IV Drip Rate: hours or minutes must be entered
    if (calc.id == 'iv_drip_rate') {
      final h = _controllers['hours']?.text.trim() ?? '';
      final m = _controllers['minutes']?.text.trim() ?? '';
      if (h.isEmpty && m.isEmpty) return false;
    }
    return true;
  }

  void _onInputChanged() {
    final calc = _calc;
    if (calc == null) return;
    final instant = ref.read(settingsProvider).instantRecalculation;

    if (!_hasSubmitted && !instant) return;

    if (!instant) {
      setState(() {
        _result = CalculatorRegistry.evaluate(calc.id, _collectInputs());
      });
      return;
    }

    if (_allVisibleRequiredInputsPresent(calc)) {
      final res = CalculatorRegistry.evaluate(calc.id, _collectInputs());
      setState(() {
        _result = res;
      });
    } else if (_hasSubmitted) {
      setState(() {
        _result = CalculatorRegistry.evaluate(calc.id, _collectInputs());
      });
    } else {
      setState(() {
        _result = null;
      });
    }
  }

  void _onCalculatePressed() {
    final calc = _calc;
    if (calc == null) return;
    FocusScope.of(context).unfocus();
    final inputs = _collectInputs();
    final res = CalculatorRegistry.evaluate(calc.id, inputs);
    setState(() {
      _hasSubmitted = true;
      _result = res;
    });

    if (res.isValid && ref.read(settingsProvider).recordHistory) {
      _recordHistory(calc, inputs, res);
    }
  }

  void _recordHistory(
    CalculatorDefinition calc,
    Map<String, dynamic> inputs,
    CalculationResult res,
  ) {
    final summaryParts = <String>[];
    for (final spec in calc.inputs) {
      if (!_isVisible(spec)) continue;
      if (spec.type == CalculatorInputType.number ||
          spec.type == CalculatorInputType.integer) {
        final raw = inputs[spec.key]?.toString() ?? '';
        if (raw.isEmpty) continue;
        final unitStr = spec.unitKey != null
            ? (_selectedUnits[spec.unitKey!] ??
                _selectedOptions[spec.unitKey!] ??
                '')
            : (spec.unit ?? '');
        summaryParts.add(
          '${spec.label}: $raw${unitStr.isNotEmpty ? ' $unitStr' : ''}',
        );
      } else if (_selectedOptions.containsKey(spec.key)) {
        final val = _selectedOptions[spec.key]!;
        final optLabel = spec.options
                .where((o) => o.value == val)
                .map((o) => o.label)
                .firstOrNull ??
            val;
        summaryParts.add('${spec.label}: $optLabel');
      }
    }

    final inputSummary = summaryParts.join(', ');
    final resultSummary =
        '${res.formattedPrimary ?? ''} ${res.primaryUnit ?? ''}'.trim();
    final sig = '${calc.id}|$inputSummary|$resultSummary';
    if (sig == _lastLoggedSignature) return;
    _lastLoggedSignature = sig;

    final entry = CalculationHistoryEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      calculatorId: calc.id,
      calculatorName: calc.name,
      timestampIso: DateTime.now().toIso8601String(),
      inputSummary: inputSummary,
      resultSummary: resultSummary,
      classification: res.classification,
    );
    ref.read(historyProvider.notifier).addEntry(entry);
  }

  void _resetForm() {
    final calc = _calc;
    if (calc == null) return;
    for (final ctrl in _controllers.values) {
      ctrl.clear();
    }
    _selectedOptions.clear();
    _selectedUnits.clear();
    _initFormState(calc);
    setState(() {
      _hasSubmitted = false;
      _result = null;
      _lastLoggedSignature = null;
    });
  }

  String _buildShareText(CalculatorDefinition calc, CalculationResult res) {
    final buf = StringBuffer()
      ..writeln('${calc.name} (${ClinicalConstants.appName})')
      ..writeln(
        'Result: ${res.formattedPrimary ?? ''} ${res.primaryUnit ?? ''}'.trim(),
      );
    if (res.classification != null) {
      buf.writeln('Classification: ${res.classification}');
    }
    for (final sec in res.secondaryValues) {
      buf.writeln('${sec.label}: ${sec.value} ${sec.unit}'.trim());
    }
    if (res.formulaUsed != null) {
      buf.writeln('Formula: ${res.formulaUsed}');
    }
    buf
      ..writeln()
      ..writeln(ClinicalConstants.globalDisclaimer);
    return buf.toString();
  }

  Future<void> _copyResult() async {
    final calc = _calc;
    final res = _result;
    if (calc == null || res == null || !res.isValid) return;
    await Clipboard.setData(ClipboardData(text: _buildShareText(calc, res)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result copied to clipboard')),
      );
    }
  }

  Future<void> _shareResult() async {
    final calc = _calc;
    final res = _result;
    if (calc == null || res == null || !res.isValid) return;
    final shared = await ShareService.shareText(
      _buildShareText(calc, res),
      subject: '${calc.name} — VAIDYA',
    );
    if (!shared && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final calc = _calc;
    if (calc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Calculator Not Found')),
        body: const Center(child: Text('Requested calculator was not found.')),
      );
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final favourites = ref.watch(favouritesProvider);
    final isFavourite = favourites.contains(calc.id);
    final errors = _result?.validationErrors ?? const <String, String>{};

    return Scaffold(
      appBar: AppBar(
        title: Text(
          calc.shortName,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: () =>
                ref.read(favouritesProvider.notifier).toggle(calc.id),
            tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
            icon: Icon(
              isFavourite ? Icons.bookmark : Icons.bookmark_border,
            ),
          ),
          IconButton(
            onPressed: () => showFormulaInfoSheet(context, calc),
            tooltip: 'Formula & clinical references',
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            // Header Description Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceSubtleDark
                    : AppColors.surfaceSubtleLight,
                borderRadius: AppTheme.cardRadius,
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(calc.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(calc.description, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Input Section Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Clinical Inputs', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 14),
                    ...calc.inputs.where(_isVisible).map((spec) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildInputControl(spec, errors[spec.key]),
                      );
                    }),
                    const SizedBox(height: 4),
                    ElevatedButton(
                      onPressed: _onCalculatePressed,
                      child: const Text('Calculate'),
                    ),
                  ],
                ),
              ),
            ),

            // Result Section (STRICTLY never displayed before valid inputs)
            if (_result != null && _result!.isValid) ...[
              const SizedBox(height: 16),
              ResultPanel(
                result: _result!,
                onCopy: _copyResult,
                onShare: _shareResult,
              ),
            ] else if (_hasSubmitted &&
                _result != null &&
                !_result!.isValid &&
                _result!.validationErrors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.dangerBgDark
                      : AppColors.dangerBgLight,
                  borderRadius: AppTheme.inputRadius,
                  border: Border.all(
                    color: AppColors.danger.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  _result!.validationErrors.values.first,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFF87171) : AppColors.danger,
                  ),
                ),
              ),
            ],

            // Bottom Utility Actions
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reset'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(favouritesProvider.notifier).toggle(calc.id),
                  icon: Icon(
                    isFavourite ? Icons.bookmark : Icons.bookmark_border,
                    size: 18,
                  ),
                  label: Text(isFavourite ? 'Favourited' : 'Favourite'),
                ),
                if (_result != null && _result!.isValid) ...[
                  OutlinedButton.icon(
                    onPressed: _copyResult,
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Copy'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _shareResult,
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share'),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),
            Text(
              'Source: ${calc.formulaReference.formulaName} · ${calc.formulaReference.sourceOrganization} (${calc.formulaReference.publicationYear})',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputControl(CalculatorInputSpec spec, String? errorText) {
    final theme = Theme.of(context);
    switch (spec.type) {
      case CalculatorInputType.number:
      case CalculatorInputType.integer:
        final dynamicUnit = spec.unitKey != null
            ? (_selectedUnits[spec.unitKey!] ??
                _selectedOptions[spec.unitKey!] ??
                spec.unit)
            : spec.unit;
        return ClinicalInputField(
          label: spec.label,
          controller: _controllers[spec.key]!,
          required: spec.required,
          allowDecimal: spec.type == CalculatorInputType.number,
          unit: dynamicUnit,
          unitOptions: spec.unitOptions,
          selectedUnit: spec.unitKey != null ? _selectedUnits[spec.unitKey!] : null,
          onUnitChanged: spec.unitKey != null && spec.unitOptions != null
              ? (val) {
                  setState(() {
                    _selectedUnits[spec.unitKey!] = val;
                  });
                  _onInputChanged();
                }
              : null,
          exampleHint: spec.exampleHint,
          helperText: spec.helperText,
          errorText: errorText,
          onChanged: (_) => _onInputChanged(),
        );

      case CalculatorInputType.date:
        final rawIso = _selectedOptions[spec.key];
        final parsed = rawIso != null ? DateTime.tryParse(rawIso) : null;
        final display = parsed != null
            ? '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}'
            : 'Select date';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                text: spec.label,
                style: theme.textTheme.labelLarge,
                children: spec.required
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
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: parsed ?? now,
                  firstDate: DateTime(now.year - 2),
                  lastDate: DateTime(now.year + 2),
                );
                if (picked != null) {
                  setState(() {
                    _selectedOptions[spec.key] =
                        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                  });
                  _onInputChanged();
                }
              },
              borderRadius: AppTheme.inputRadius,
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: errorText,
                  helperText: spec.helperText,
                  prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  suffixIcon: parsed != null
                      ? IconButton(
                          tooltip: 'Clear date',
                          onPressed: () {
                            setState(() {
                              _selectedOptions.remove(spec.key);
                            });
                            _onInputChanged();
                          },
                          icon: const Icon(Icons.close, size: 18),
                        )
                      : null,
                ),
                child: Text(
                  display,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: parsed != null ? FontWeight.w600 : FontWeight.w400,
                    color: parsed != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        );

      case CalculatorInputType.segmented:
        final current = _selectedOptions[spec.key];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(spec.label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                emptySelectionAllowed: current == null,
                segments: spec.options
                    .map(
                      (opt) => ButtonSegment<String>(
                        value: opt.value,
                        label: Text(
                          opt.label,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(growable: false),
                selected: current != null ? {current} : <String>{},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  setState(() {
                    _selectedOptions[spec.key] = selection.first;
                  });
                  _onInputChanged();
                },
              ),
            ),
            if (spec.helperText != null) ...[
              const SizedBox(height: 4),
              Text(spec.helperText!, style: theme.textTheme.bodySmall),
            ],
            if (errorText != null) ...[
              const SizedBox(height: 4),
              Text(
                errorText,
                style: const TextStyle(fontSize: 12, color: AppColors.danger),
              ),
            ],
          ],
        );

      case CalculatorInputType.dropdown:
        final current = _selectedOptions[spec.key];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(spec.label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              key: ValueKey('${spec.key}_${current ?? 'none'}'),
              initialValue: current,
              hint: const Text('Select option'),
              isExpanded: true,
              items: spec.options
                  .map(
                    (opt) => DropdownMenuItem<String>(
                      value: opt.value,
                      child: Text(
                        opt.subtitle != null
                            ? '${opt.label} — ${opt.subtitle}'
                            : opt.label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (val) {
                if (val == null) return;
                setState(() {
                  _selectedOptions[spec.key] = val;
                });
                _onInputChanged();
              },
            ),
            if (errorText != null) ...[
              const SizedBox(height: 4),
              Text(
                errorText,
                style: const TextStyle(fontSize: 12, color: AppColors.danger),
              ),
            ],
          ],
        );

      case CalculatorInputType.toggle:
        final current = _selectedOptions[spec.key] == 'true';
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(spec.label, style: theme.textTheme.labelLarge),
          value: current,
          onChanged: (val) {
            setState(() {
              _selectedOptions[spec.key] = val.toString();
            });
            _onInputChanged();
          },
        );
    }
  }
}
