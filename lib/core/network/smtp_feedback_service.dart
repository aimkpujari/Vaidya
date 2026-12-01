import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/env_config.dart';

/// Exception thrown when direct SMTP feedback delivery cannot complete.
class SmtpException implements Exception {
  const SmtpException(this.message, {this.isConfigMissing = false});

  final String message;
  final bool isConfigMissing;

  @override
  String toString() => message;
}

typedef EnvLoader = Future<EnvConfig> Function();
typedef SocketConnector = Future<Socket> Function(
  String host,
  int port,
  Duration timeout,
);

/// Pure-Dart RFC 5321 / RFC 4954 SMTP-over-TLS client for sending VAIDYA feedback
/// directly from `amit.sam124@gmail.com` to `amitkpujari@gmail.com` without
/// opening an external email application.
class SmtpFeedbackService {
  SmtpFeedbackService({
    EnvLoader? loadEnv,
    SocketConnector? connectTls,
    this.timeout = const Duration(seconds: 20),
  })  : _loadEnv = loadEnv ?? EnvConfig.load,
        _connectTls = connectTls ?? _defaultTlsConnect;

  final EnvLoader _loadEnv;
  final SocketConnector _connectTls;
  final Duration timeout;

  static Future<Socket> _defaultTlsConnect(
    String host,
    int port,
    Duration timeout,
  ) {
    return SecureSocket.connect(host, port, timeout: timeout);
  }

  /// Sends feedback directly via SMTP using credentials loaded from `.env`.
  Future<void> sendFeedback({
    required String subject,
    required String body,
  }) async {
    final env = await _loadEnv();
    if (!env.isSmtpConfigured) {
      throw const SmtpException(
        'Direct SMTP is not configured in this build. Please use Copy Feedback Text below.',
        isConfigMissing: true,
      );
    }

    if (env.smtpPort == 465) {
      final socket = await _connectWithErrorMapping(
        () => _connectTls(env.smtpHost, env.smtpPort, timeout),
      );
      final reader = _StreamLineReader(socket, timeout: timeout);
      try {
        await _runAuthenticatedSession(
          env: env,
          subject: subject,
          body: body,
          writeLine: (cmd) async {
            socket.write('$cmd\r\n');
            await socket.flush().timeout(timeout);
          },
          writeRaw: (payload) async {
            socket.write(payload);
            await socket.flush().timeout(timeout);
          },
          readReply: reader.readReply,
        );
      } finally {
        await reader.close();
        await socket.close();
      }
      return;
    }

    // STARTTLS path (e.g. port 587) via RawSocket -> RawSecureSocket.secure.
    final raw = await _connectWithErrorMapping(
      () => RawSocket.connect(env.smtpHost, env.smtpPort, timeout: timeout),
    );
    final rawSession = _RawSmtpSession(raw, timeout: timeout);
    try {
      await _expectCode(rawSession.readReply, 220, 'SMTP greeting');
      await rawSession.writeLine('EHLO vaidya.app');
      await _expectCode(rawSession.readReply, 250, 'EHLO');
      await rawSession.writeLine('STARTTLS');
      await _expectCode(rawSession.readReply, 220, 'STARTTLS');

      await rawSession.upgradeToTls();

      await rawSession.writeLine('EHLO vaidya.app');
      await _expectCode(rawSession.readReply, 250, 'EHLO after STARTTLS');

      await _authenticateAndDeliver(
        env: env,
        subject: subject,
        body: body,
        writeLine: rawSession.writeLine,
        writeRaw: rawSession.writeRaw,
        readReply: rawSession.readReply,
      );
    } finally {
      await rawSession.close();
    }
  }

  Future<T> _connectWithErrorMapping<T>(Future<T> Function() connect) async {
    try {
      return await connect();
    } on SocketException catch (e) {
      throw SmtpException(
        'Network unavailable (${e.message}). Connect to internet or copy the message below.',
      );
    } on TimeoutException {
      throw const SmtpException(
        'Connection to Gmail SMTP timed out. Please try again.',
      );
    }
  }

  Future<void> _runAuthenticatedSession({
    required EnvConfig env,
    required String subject,
    required String body,
    required Future<void> Function(String line) writeLine,
    required Future<void> Function(String payload) writeRaw,
    required Future<_SmtpReply> Function() readReply,
  }) async {
    try {
      await _expectCode(readReply, 220, 'SMTP greeting');
      await writeLine('EHLO vaidya.app');
      await _expectCode(readReply, 250, 'EHLO');
      await _authenticateAndDeliver(
        env: env,
        subject: subject,
        body: body,
        writeLine: writeLine,
        writeRaw: writeRaw,
        readReply: readReply,
      );
    } on SocketException catch (e) {
      throw SmtpException(
        'Network error during email send (${e.message}).',
      );
    } on TimeoutException {
      throw const SmtpException(
        'SMTP server timed out while sending feedback.',
      );
    }
  }

  Future<void> _authenticateAndDeliver({
    required EnvConfig env,
    required String subject,
    required String body,
    required Future<void> Function(String line) writeLine,
    required Future<void> Function(String payload) writeRaw,
    required Future<_SmtpReply> Function() readReply,
  }) async {
    final fromAddr = _sanitizeHeaderValue(env.smtpSenderEmail);
    final toAddr = _sanitizeHeaderValue(env.smtpRecipientEmail);

    await writeLine('AUTH LOGIN');
    await _expectCode(readReply, 334, 'AUTH LOGIN username prompt');
    await writeLine(base64.encode(utf8.encode(fromAddr)));
    await _expectCode(readReply, 334, 'AUTH LOGIN password prompt');
    await writeLine(base64.encode(utf8.encode(env.smtpAppPassword)));
    await _expectCode(
      readReply,
      235,
      'SMTP authentication (verify Gmail App Password in .env)',
    );

    await writeLine('MAIL FROM:<$fromAddr>');
    await _expectCode(readReply, 250, 'MAIL FROM');
    await writeLine('RCPT TO:<$toAddr>');
    await _expectCodes(readReply, const [250, 251], 'RCPT TO');

    await writeLine('DATA');
    await _expectCode(readReply, 354, 'DATA');

    final messagePayload = _buildMimeMessage(
      from: fromAddr,
      to: toAddr,
      subject: subject,
      body: body,
    );
    await writeRaw('$messagePayload\r\n.\r\n');
    await _expectCode(readReply, 250, 'DATA delivery confirmation');

    try {
      await writeLine('QUIT');
      await _expectCode(readReply, 221, 'QUIT');
    } catch (_) {
      // Message already accepted with 250 OK.
    }
  }

  static Future<void> _expectCode(
    Future<_SmtpReply> Function() readReply,
    int expected,
    String stage,
  ) async {
    await _expectCodes(readReply, [expected], stage);
  }

  static Future<void> _expectCodes(
    Future<_SmtpReply> Function() readReply,
    List<int> expectedCodes,
    String stage,
  ) async {
    final response = await readReply();
    if (!expectedCodes.contains(response.code)) {
      throw SmtpException('$stage failed (${response.code}): ${response.text}');
    }
  }

  static String _sanitizeHeaderValue(String value) {
    return value.replaceAll(RegExp(r'[\r\n<>]'), '').trim();
  }

  static String _encodeUtf8Subject(String subject) {
    final clean = subject.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    final b64 = base64.encode(utf8.encode(clean));
    return '=?UTF-8?B?$b64?=';
  }

  static String _buildMimeMessage({
    required String from,
    required String to,
    required String subject,
    required String body,
  }) {
    final encodedBody = _wrapBase64(base64.encode(utf8.encode(body)));
    final now = HttpDate.format(DateTime.now().toUtc());
    return [
      'From: VAIDYA App <$from>',
      'To: <$to>',
      'Subject: ${_encodeUtf8Subject(subject)}',
      'Date: $now',
      'MIME-Version: 1.0',
      'Content-Type: text/plain; charset=utf-8',
      'Content-Transfer-Encoding: base64',
      '',
      encodedBody,
    ].join('\r\n');
  }

  static String _wrapBase64(String b64, {int lineLength = 76}) {
    if (b64.length <= lineLength) return b64;
    final out = StringBuffer();
    for (var i = 0; i < b64.length; i += lineLength) {
      if (i > 0) out.write('\r\n');
      final end = (i + lineLength < b64.length) ? i + lineLength : b64.length;
      out.write(b64.substring(i, end));
    }
    return out.toString();
  }
}

class _SmtpReply {
  const _SmtpReply(this.code, this.text);

  final int code;
  final String text;
}

class _LineAccumulator {
  final List<int> _buffer = <int>[];
  final List<String> lines = <String>[];
  Completer<void>? _waiter;
  Object? error;
  bool done = false;

  void addBytes(List<int> chunk) {
    _buffer.addAll(chunk);
    while (true) {
      final lfIdx = _buffer.indexOf(10);
      if (lfIdx < 0) break;
      final lineBytes = _buffer.sublist(0, lfIdx);
      _buffer.removeRange(0, lfIdx + 1);
      if (lineBytes.isNotEmpty && lineBytes.last == 13) {
        lineBytes.removeLast();
      }
      lines.add(utf8.decode(lineBytes, allowMalformed: true));
    }
    notify();
  }

  void notify() {
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) {
      _waiter = null;
      waiter.complete();
    }
  }

  Future<String> nextLine(Duration timeout) async {
    while (lines.isEmpty) {
      if (error != null) {
        throw SmtpException('SMTP socket error: $error');
      }
      if (done) {
        throw const SmtpException('SMTP server closed connection unexpectedly.');
      }
      _waiter ??= Completer<void>();
      await _waiter!.future.timeout(timeout);
    }
    return lines.removeAt(0);
  }

  Future<_SmtpReply> readReply(Duration timeout) async {
    final textParts = <String>[];
    int? code;
    while (true) {
      final line = await nextLine(timeout);
      if (line.length < 3) {
        throw SmtpException('Malformed SMTP reply: "$line"');
      }
      code = int.tryParse(line.substring(0, 3));
      if (code == null) {
        throw SmtpException('Invalid SMTP status code in: "$line"');
      }
      final sep = line.length > 3 ? line[3] : ' ';
      textParts.add(line.length > 4 ? line.substring(4) : '');
      if (sep != '-') {
        return _SmtpReply(code, textParts.join('\n'));
      }
    }
  }
}

class _StreamLineReader {
  _StreamLineReader(Socket socket, {required this.timeout}) {
    _sub = socket.listen(
      _acc.addBytes,
      onError: (Object e) {
        _acc.error = e;
        _acc.notify();
      },
      onDone: () {
        _acc.done = true;
        _acc.notify();
      },
      cancelOnError: true,
    );
  }

  final Duration timeout;
  final _LineAccumulator _acc = _LineAccumulator();
  StreamSubscription<List<int>>? _sub;

  Future<_SmtpReply> readReply() => _acc.readReply(timeout);

  Future<void> close() async {
    await _sub?.cancel();
    _sub = null;
  }
}

class _RawSmtpSession {
  _RawSmtpSession(this._raw, {required this.timeout}) {
    _attach(_raw);
  }

  RawSocket _raw;
  final Duration timeout;
  final _LineAccumulator _acc = _LineAccumulator();
  StreamSubscription<RawSocketEvent>? _sub;

  void _attach(RawSocket sock) {
    _sub = sock.listen(
      (event) {
        if (event == RawSocketEvent.read) {
          final bytes = _raw.read();
          if (bytes != null && bytes.isNotEmpty) {
            _acc.addBytes(bytes);
          }
        } else if (event == RawSocketEvent.readClosed ||
            event == RawSocketEvent.closed) {
          _acc.done = true;
          _acc.notify();
        }
      },
      onError: (Object e) {
        _acc.error = e;
        _acc.notify();
      },
      onDone: () {
        _acc.done = true;
        _acc.notify();
      },
    );
  }

  Future<void> upgradeToTls() async {
    final secured = await RawSecureSocket.secure(_raw, subscription: _sub);
    _raw = secured;
    _attach(_raw);
  }

  Future<void> writeLine(String line) => writeRaw('$line\r\n');

  Future<void> writeRaw(String data) async {
    final bytes = utf8.encode(data);
    var offset = 0;
    while (offset < bytes.length) {
      final written = _raw.write(bytes, offset);
      offset += written;
      if (offset < bytes.length) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }
  }

  Future<_SmtpReply> readReply() => _acc.readReply(timeout);

  Future<void> close() async {
    await _sub?.cancel();
    await _raw.close();
  }
}
