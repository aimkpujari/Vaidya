import '../constants/clinical_constants.dart';

/// SMTP & environment configuration loaded from compile-time `--dart-define`
/// values (never bundled from `.env` assets in release builds).
class EnvConfig {
  const EnvConfig({
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpSenderEmail,
    required this.smtpRecipientEmail,
    required this.smtpAppPassword,
  });

  final String smtpHost;
  final int smtpPort;
  final String smtpSenderEmail;
  final String smtpRecipientEmail;
  final String smtpAppPassword;

  bool get isSmtpConfigured => smtpAppPassword.isNotEmpty;

  static const String _defineHost = String.fromEnvironment('SMTP_HOST');
  static const String _definePort = String.fromEnvironment('SMTP_PORT');
  static const String _defineSender = String.fromEnvironment(
    'SMTP_SENDER_EMAIL',
  );
  static const String _defineRecipient = String.fromEnvironment(
    'SMTP_RECIPIENT_EMAIL',
  );
  static const String _definePassword = String.fromEnvironment(
    'SMTP_APP_PASSWORD',
  );
  static const String _defineGmailPassword = String.fromEnvironment(
    'GMAIL_APP_PASSWORD',
  );

  /// Parses raw `.env` file text into a key-value map.
  static Map<String, String> parseDotEnv(String raw) {
    final result = <String, String>{};
    for (final rawLine in raw.split(RegExp(r'\r?\n'))) {
      var line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('export ')) {
        line = line.substring(7).trim();
      }
      final idx = line.indexOf('=');
      if (idx <= 0) continue;
      final key = line.substring(0, idx).trim();
      var value = line.substring(idx + 1).trim();
      if (value.length >= 2 &&
          ((value.startsWith('"') && value.endsWith('"')) ||
              (value.startsWith("'") && value.endsWith("'")))) {
        value = value.substring(1, value.length - 1);
      }
      result[key] = value;
    }
    return result;
  }

  /// Normalizes a Gmail 16-character App Password (Google shows spaces every
  /// 4 characters, which must be stripped for SMTP authentication).
  static String normalizeAppPassword(String raw) {
    return raw.replaceAll(RegExp(r'\s+'), '');
  }

  /// Builds an [EnvConfig] from parsed `.env` entries merged with optional
  /// compile-time `--dart-define` overrides.
  static EnvConfig fromMap(Map<String, String> env) {
    String pick(String defineVal, List<String> keys, String fallback) {
      if (defineVal.trim().isNotEmpty) return defineVal.trim();
      for (final k in keys) {
        final v = env[k]?.trim();
        if (v != null && v.isNotEmpty) return v;
      }
      return fallback;
    }

    final host = pick(_defineHost, ['SMTP_HOST'], ClinicalConstants.smtpHost);
    final portRaw = pick(
      _definePort,
      ['SMTP_PORT'],
      ClinicalConstants.smtpPort.toString(),
    );
    final port = int.tryParse(portRaw) ?? ClinicalConstants.smtpPort;
    final sender = pick(
      _defineSender,
      ['SMTP_SENDER_EMAIL'],
      ClinicalConstants.smtpSenderEmail,
    );
    final recipient = pick(
      _defineRecipient,
      ['SMTP_RECIPIENT_EMAIL'],
      ClinicalConstants.feedbackEmail,
    );
    final definePw = _definePassword.trim().isNotEmpty
        ? _definePassword
        : _defineGmailPassword;
    final password = normalizeAppPassword(
      pick(definePw, ['SMTP_APP_PASSWORD', 'GMAIL_APP_PASSWORD'], ''),
    );

    return EnvConfig(
      smtpHost: host,
      smtpPort: port,
      smtpSenderEmail: sender,
      smtpRecipientEmail: recipient,
      smtpAppPassword: password,
    );
  }

  /// Loads configuration from compile-time `--dart-define` values.
  static Future<EnvConfig> load() async {
    return fromMap(const <String, String>{});
  }
}
