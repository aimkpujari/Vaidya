import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DefaultUnitSystem {
  conventional('Conventional (mg/dL)'),
  si('SI Units (µmol/L, mmol/L)');

  const DefaultUnitSystem(this.label);
  final String label;
}

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultUnitSystem = DefaultUnitSystem.conventional,
    this.instantRecalculation = true,
    this.recordHistory = true,
  });

  final ThemeMode themeMode;
  final DefaultUnitSystem defaultUnitSystem;
  final bool instantRecalculation;
  final bool recordHistory;

  AppSettings copyWith({
    ThemeMode? themeMode,
    DefaultUnitSystem? defaultUnitSystem,
    bool? instantRecalculation,
    bool? recordHistory,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultUnitSystem: defaultUnitSystem ?? this.defaultUnitSystem,
      instantRecalculation: instantRecalculation ?? this.instantRecalculation,
      recordHistory: recordHistory ?? this.recordHistory,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'defaultUnitSystem': defaultUnitSystem.name,
        'instantRecalculation': instantRecalculation,
        'recordHistory': recordHistory,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeStr = json['themeMode']?.toString();
    final unitStr = json['defaultUnitSystem']?.toString();
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeStr,
        orElse: () => ThemeMode.system,
      ),
      defaultUnitSystem: DefaultUnitSystem.values.firstWhere(
        (u) => u.name == unitStr,
        orElse: () => DefaultUnitSystem.conventional,
      ),
      instantRecalculation: json['instantRecalculation'] as bool? ?? true,
      recordHistory: json['recordHistory'] as bool? ?? true,
    );
  }
}

/// Anonymous calculation history item (explicitly excludes PII).
class CalculationHistoryEntry {
  const CalculationHistoryEntry({
    required this.id,
    required this.calculatorId,
    required this.calculatorName,
    required this.timestampIso,
    required this.inputSummary,
    required this.resultSummary,
    this.classification,
  });

  final String id;
  final String calculatorId;
  final String calculatorName;
  final String timestampIso;
  final String inputSummary;
  final String resultSummary;
  final String? classification;

  DateTime get timestamp => DateTime.tryParse(timestampIso) ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'calculatorId': calculatorId,
        'calculatorName': calculatorName,
        'timestampIso': timestampIso,
        'inputSummary': inputSummary,
        'resultSummary': resultSummary,
        'classification': classification,
      };

  factory CalculationHistoryEntry.fromJson(Map<String, dynamic> json) {
    return CalculationHistoryEntry(
      id: json['id']?.toString() ?? '',
      calculatorId: json['calculatorId']?.toString() ?? '',
      calculatorName: json['calculatorName']?.toString() ?? '',
      timestampIso: json['timestampIso']?.toString() ?? '',
      inputSummary: json['inputSummary']?.toString() ?? '',
      resultSummary: json['resultSummary']?.toString() ?? '',
      classification: json['classification']?.toString(),
    );
  }
}

/// Offline persistence repository backed by [SharedPreferences].
class LocalStorageRepository {
  LocalStorageRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyFavourites = 'vaidya_favourites_v1';
  static const String _keyRecent = 'vaidya_recent_v1';
  static const String _keyHistory = 'vaidya_history_v1';
  static const String _keySettings = 'vaidya_settings_v1';
  static const int maxRecentCount = 5;
  static const int maxHistoryCount = 100;

  List<String> loadFavourites() {
    return List<String>.from(_prefs.getStringList(_keyFavourites) ?? const []);
  }

  Future<void> saveFavourites(List<String> ids) async {
    await _prefs.setStringList(_keyFavourites, ids);
  }

  List<String> loadRecent() {
    return List<String>.from(_prefs.getStringList(_keyRecent) ?? const []);
  }

  Future<void> saveRecent(List<String> ids) async {
    await _prefs.setStringList(
      _keyRecent,
      ids.take(maxRecentCount).toList(growable: false),
    );
  }

  List<CalculationHistoryEntry> loadHistory() {
    final raw = _prefs.getString(_keyHistory);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CalculationHistoryEntry.fromJson)
          .where((e) => e.calculatorId.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<CalculationHistoryEntry> entries) async {
    final encoded = jsonEncode(
      entries.take(maxHistoryCount).map((e) => e.toJson()).toList(),
    );
    await _prefs.setString(_keyHistory, encoded);
  }

  Future<void> clearHistory() async {
    await _prefs.remove(_keyHistory);
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_keySettings);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }
}
