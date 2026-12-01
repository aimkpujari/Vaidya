import 'dart:math' as math;

/// Pure-Dart input parsing and clinical validation helpers.
abstract final class InputValidation {
  /// Parses a numeric input that may be a [num] or [String].
  /// Returns null if missing/blank or invalid number.
  static double? parseNumber(dynamic raw) {
    if (raw == null) return null;
    if (raw is num) {
      final v = raw.toDouble();
      return (v.isNaN || v.isInfinite) ? null : v;
    }
    if (raw is String) {
      final trimmed = raw.trim().replaceAll(',', '');
      if (trimmed.isEmpty) return null;
      final parsed = double.tryParse(trimmed);
      if (parsed == null || parsed.isNaN || parsed.isInfinite) return null;
      return parsed;
    }
    return null;
  }

  static bool isMissing(dynamic raw) {
    if (raw == null) return true;
    if (raw is String && raw.trim().isEmpty) return true;
    return false;
  }

  /// Validates a required positive finite number (> 0).
  static double? requirePositive(
    Map<String, dynamic> inputs,
    String key,
    String label,
    Map<String, String> errors, {
    double? maxReasonable,
  }) {
    final raw = inputs[key];
    if (isMissing(raw)) {
      errors[key] = '$label is required.';
      return null;
    }
    final value = parseNumber(raw);
    if (value == null) {
      errors[key] = 'Enter a valid numeric value for $label.';
      return null;
    }
    if (value <= 0) {
      errors[key] = '$label must be greater than 0.';
      return null;
    }
    if (maxReasonable != null && value > maxReasonable) {
      errors[key] = '$label exceeds maximum supported limit ($maxReasonable).';
      return null;
    }
    return value;
  }

  /// Validates a required non-negative finite number (>= 0).
  static double? requireNonNegative(
    Map<String, dynamic> inputs,
    String key,
    String label,
    Map<String, String> errors, {
    double? maxReasonable,
  }) {
    final raw = inputs[key];
    if (isMissing(raw)) {
      errors[key] = '$label is required.';
      return null;
    }
    final value = parseNumber(raw);
    if (value == null) {
      errors[key] = 'Enter a valid numeric value for $label.';
      return null;
    }
    if (value < 0) {
      errors[key] = '$label cannot be negative.';
      return null;
    }
    if (maxReasonable != null && value > maxReasonable) {
      errors[key] = '$label exceeds maximum supported limit ($maxReasonable).';
      return null;
    }
    return value;
  }

  /// Validates an optional non-negative finite number.
  /// Returns null with no error if omitted; records an error if malformed or < 0.
  static double? optionalNonNegative(
    Map<String, dynamic> inputs,
    String key,
    String label,
    Map<String, String> errors,
  ) {
    final raw = inputs[key];
    if (isMissing(raw)) return null;
    final value = parseNumber(raw);
    if (value == null) {
      errors[key] = 'Enter a valid numeric value for $label.';
      return null;
    }
    if (value < 0) {
      errors[key] = '$label cannot be negative.';
      return null;
    }
    return value;
  }

  /// Validates an optional positive finite number (> 0).
  static double? optionalPositive(
    Map<String, dynamic> inputs,
    String key,
    String label,
    Map<String, String> errors,
  ) {
    final raw = inputs[key];
    if (isMissing(raw)) return null;
    final value = parseNumber(raw);
    if (value == null) {
      errors[key] = 'Enter a valid numeric value for $label.';
      return null;
    }
    if (value <= 0) {
      errors[key] = '$label must be greater than 0.';
      return null;
    }
    return value;
  }

  /// Checks whether all required keys are present (used to keep results hidden
  /// before the clinician begins entering inputs).
  static bool hasAnyInput(
    Map<String, dynamic> inputs,
    Iterable<String> numericKeys,
  ) {
    for (final k in numericKeys) {
      if (!isMissing(inputs[k])) return true;
    }
    return false;
  }

  /// Formats a number to [decimals] decimal places without trailing artifacts.
  static String fmt(double value, [int decimals = 1]) {
    if (value.isNaN || value.isInfinite) return '—';
    final factor = math.pow(10, decimals);
    final rounded = (value * factor).round() / factor;
    final normalized = rounded == 0 ? 0.0 : rounded;
    return normalized.toStringAsFixed(decimals);
  }
}
