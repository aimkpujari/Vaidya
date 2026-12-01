import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaidya/core/config/env_config.dart';
import 'package:vaidya/core/network/smtp_feedback_service.dart';

void main() {
  group('EnvConfig', () {
    test('parses dotenv key-value lines with quotes and comments', () {
      const raw = '''
# Comment line
SMTP_HOST=smtp.gmail.com
SMTP_PORT="465"
SMTP_SENDER_EMAIL='amit.sam124@gmail.com'
SMTP_RECIPIENT_EMAIL=amitkpujari@gmail.com
SMTP_APP_PASSWORD=abcd efgh ijkl mnop
''';
      final parsed = EnvConfig.parseDotEnv(raw);
      final cfg = EnvConfig.fromMap(parsed);

      expect(cfg.smtpHost, 'smtp.gmail.com');
      expect(cfg.smtpPort, 465);
      expect(cfg.smtpSenderEmail, 'amit.sam124@gmail.com');
      expect(cfg.smtpRecipientEmail, 'amitkpujari@gmail.com');
      expect(cfg.smtpAppPassword, 'abcdefghijklmnop');
      expect(cfg.isSmtpConfigured, isTrue);
    });

    test('reports unconfigured SMTP when app password is blank', () {
      final cfg = EnvConfig.fromMap({'SMTP_APP_PASSWORD': '   '});
      expect(cfg.isSmtpConfigured, isFalse);
      expect(cfg.smtpSenderEmail, 'amit.sam124@gmail.com');
      expect(cfg.smtpRecipientEmail, 'amitkpujari@gmail.com');
    });
  });

  group('SmtpFeedbackService', () {
    test('throws config-missing SmtpException when password is empty', () async {
      final service = SmtpFeedbackService(
        loadEnv: () async => const EnvConfig(
          smtpHost: 'smtp.gmail.com',
          smtpPort: 465,
          smtpSenderEmail: 'amit.sam124@gmail.com',
          smtpRecipientEmail: 'amitkpujari@gmail.com',
          smtpAppPassword: '',
        ),
      );

      expect(
        () => service.sendFeedback(subject: 'Test', body: 'Hello'),
        throwsA(
          isA<SmtpException>().having(
            (e) => e.isConfigMissing,
            'isConfigMissing',
            isTrue,
          ),
        ),
      );
    });

    test('delivers UTF-8 message from amit.sam124 to amitkpujari over SMTP', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);

      final receivedCommands = <String>[];
      final receivedPayload = StringBuffer();

      server.listen((client) {
        client.write('220 localhost ESMTP VAIDYA-Test\r\n');
        var inDataMode = false;
        var buf = '';
        var authStep = 0;

        client.listen((chunk) {
          buf += utf8.decode(chunk);
          while (true) {
            final idx = buf.indexOf('\r\n');
            if (idx < 0) break;
            final line = buf.substring(0, idx);
            buf = buf.substring(idx + 2);

            if (inDataMode) {
              if (line == '.') {
                inDataMode = false;
                client.write('250 2.0.0 OK queued\r\n');
              } else {
                receivedPayload.writeln(line);
              }
              continue;
            }

            receivedCommands.add(line);
            if (line.startsWith('EHLO')) {
              client.write('250-localhost hello\r\n250 AUTH LOGIN PLAIN\r\n');
            } else if (line == 'AUTH LOGIN') {
              authStep = 1;
              client.write('334 VXNlcm5hbWU6\r\n');
            } else if (authStep == 1) {
              authStep = 2;
              client.write('334 UGFzc3dvcmQ6\r\n');
            } else if (authStep == 2) {
              authStep = 0;
              client.write('235 2.7.0 Accepted\r\n');
            } else if (line.startsWith('MAIL FROM:')) {
              client.write('250 2.1.0 OK\r\n');
            } else if (line.startsWith('RCPT TO:')) {
              client.write('250 2.1.5 OK\r\n');
            } else if (line == 'DATA') {
              inDataMode = true;
              client.write('354 Go ahead\r\n');
            } else if (line == 'QUIT') {
              client.write('221 2.0.0 closing\r\n');
              client.close();
            }
          }
        });
      });

      final service = SmtpFeedbackService(
        loadEnv: () async => EnvConfig(
          smtpHost: '127.0.0.1',
          smtpPort: 465,
          smtpSenderEmail: 'amit.sam124@gmail.com',
          smtpRecipientEmail: 'amitkpujari@gmail.com',
          smtpAppPassword: 'testapppassword16',
        ),
        connectTls: (host, port, timeout) =>
            Socket.connect('127.0.0.1', server.port, timeout: timeout),
      );

      await service.sendFeedback(
        subject: '[VAIDYA Formula Request] Add NEWS2',
        body: 'VAIDYA वैद्य clinical formula feedback test.',
      );

      expect(receivedCommands, contains('EHLO vaidya.app'));
      expect(receivedCommands, contains('AUTH LOGIN'));
      expect(
        receivedCommands,
        contains(base64.encode(utf8.encode('amit.sam124@gmail.com'))),
      );
      expect(
        receivedCommands,
        contains(base64.encode(utf8.encode('testapppassword16'))),
      );
      expect(
        receivedCommands,
        contains('MAIL FROM:<amit.sam124@gmail.com>'),
      );
      expect(
        receivedCommands,
        contains('RCPT TO:<amitkpujari@gmail.com>'),
      );
      expect(receivedCommands, contains('DATA'));
      expect(receivedCommands, contains('QUIT'));

      final mime = receivedPayload.toString();
      expect(mime, contains('From: VAIDYA App <amit.sam124@gmail.com>'));
      expect(mime, contains('To: <amitkpujari@gmail.com>'));
      expect(mime, contains('Content-Transfer-Encoding: base64'));
      expect(
        mime.replaceAll('\r\n', '').replaceAll('\n', ''),
        contains(
          base64.encode(
            utf8.encode('VAIDYA वैद्य clinical formula feedback test.'),
          ),
        ),
      );
    });

    test('surfaces 535 authentication failure clearly', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);

      server.listen((client) {
        client.write('220 localhost ESMTP\r\n');
        var step = 0;
        var buf = '';
        client.listen((chunk) {
          buf += utf8.decode(chunk);
          while (true) {
            final idx = buf.indexOf('\r\n');
            if (idx < 0) break;
            final line = buf.substring(0, idx);
            buf = buf.substring(idx + 2);
            if (line.startsWith('EHLO')) {
              client.write('250 OK\r\n');
            } else if (line == 'AUTH LOGIN') {
              step = 1;
              client.write('334 VXNlcm5hbWU6\r\n');
            } else if (step == 1) {
              step = 2;
              client.write('334 UGFzc3dvcmQ6\r\n');
            } else if (step == 2) {
              client.write('535 5.7.8 Username and Password not accepted\r\n');
              client.close();
            }
          }
        });
      });

      final service = SmtpFeedbackService(
        loadEnv: () async => EnvConfig(
          smtpHost: '127.0.0.1',
          smtpPort: 465,
          smtpSenderEmail: 'amit.sam124@gmail.com',
          smtpRecipientEmail: 'amitkpujari@gmail.com',
          smtpAppPassword: 'wrongpassword',
        ),
        connectTls: (host, port, timeout) =>
            Socket.connect('127.0.0.1', server.port, timeout: timeout),
      );

      await expectLater(
        () => service.sendFeedback(subject: 'Sub', body: 'Body'),
        throwsA(
          isA<SmtpException>().having(
            (e) => e.message,
            'message',
            contains('535'),
          ),
        ),
      );
    });
  });
}
