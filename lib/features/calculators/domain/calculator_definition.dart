import 'calculator_category.dart';
import 'formula_reference.dart';

/// Describes the type of an input field in a calculator form.
enum CalculatorInputType {
  number,
  integer,
  date,
  segmented,
  dropdown,
  toggle,
}

/// Defines a single option for segmented or dropdown inputs.
class InputOption {
  const InputOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final String value;
  final String label;
  final String? subtitle;
}

/// Specification for one input field on a calculator screen.
class CalculatorInputSpec {
  const CalculatorInputSpec({
    required this.key,
    required this.label,
    required this.type,
    this.unit,
    this.unitOptions,
    this.unitKey,
    this.required = true,
    this.exampleHint,
    this.helperText,
    this.options = const [],
    this.defaultOptionValue,
    this.visibleWhenKey,
    this.visibleWhenValues,
  });

  final String key;
  final String label;
  final CalculatorInputType type;
  final String? unit;
  final List<String>? unitOptions;
  final String? unitKey;
  final bool required;
  final String? exampleHint;
  final String? helperText;
  final List<InputOption> options;
  final String? defaultOptionValue;

  /// Optional conditional visibility based on another input's selected value.
  final String? visibleWhenKey;
  final List<String>? visibleWhenValues;
}

/// Metadata and input schema for one clinical calculator.
class CalculatorDefinition {
  const CalculatorDefinition({
    required this.id,
    required this.number,
    required this.name,
    required this.shortName,
    required this.abbreviation,
    required this.category,
    required this.description,
    required this.searchTerms,
    required this.formulaReference,
    required this.inputs,
    this.isQuickAccess = false,
  });

  final String id;
  final int number;
  final String name;
  final String shortName;
  final String abbreviation;
  final CalculatorCategory category;
  final String description;
  final List<String> searchTerms;
  final FormulaReference formulaReference;
  final List<CalculatorInputSpec> inputs;
  final bool isQuickAccess;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    final tokens = q.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final haystack = [
      name,
      shortName,
      abbreviation,
      category.label,
      description,
      formulaReference.formulaName,
      ...searchTerms,
    ].join(' ').toLowerCase();
    return tokens.every(haystack.contains);
  }
}
