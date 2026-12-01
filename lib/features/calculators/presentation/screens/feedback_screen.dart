import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/clinical_constants.dart';
import '../../../../core/network/smtp_feedback_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/calculator_category.dart';
import '../providers/app_providers.dart';

/// Feedback & Additional Formula Request form that sends messages directly over
/// encrypted SMTP (`amit.sam124@gmail.com` -> `amitkpujari@gmail.com`) without
/// opening an external email app.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();

  String _feedbackType = 'Formula Request';
  String _department = 'General / Multiple';
  bool _isSending = false;
  String? _statusMessage;
  bool _statusIsError = false;

  static const List<String> _feedbackTypes = [
    'Formula Request',
    'Clinical Advice',
    'Improvement',
    'Bug Report',
  ];

  late final List<String> _departments = [
    'General / Multiple',
    ...CalculatorCategory.values.map((c) => c.label),
    'Other Specialty',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subjectCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  String _buildSubject() {
    return '[VAIDYA $_feedbackType] ${_subjectCtrl.text.trim()}';
  }

  String _buildBody() {
    final sender = _nameCtrl.text.trim();
    final subject = _subjectCtrl.text.trim();
    final details = _detailsCtrl.text.trim();
    final now = DateTime.now();
    final timestamp =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';

    final buf = StringBuffer()
      ..writeln('==================================================')
      ..writeln('VAIDYA CLINICAL FEEDBACK REPORT')
      ..writeln('==================================================')
      ..writeln()
      ..writeln('[SUBMISSION SUMMARY]')
      ..writeln('• Feedback Type : $_feedbackType')
      ..writeln('• Department    : $_department')
      ..writeln(
        '• Clinician     : ${sender.isEmpty ? 'Not specified' : sender}',
      )
      ..writeln('• Subject       : $subject')
      ..writeln('• Submitted At  : $timestamp')
      ..writeln()
      ..writeln('[DETAILS / REQUESTED FORMULA / ADVICE]')
      ..writeln('--------------------------------------------------')
      ..writeln(details)
      ..writeln('--------------------------------------------------')
      ..writeln()
      ..writeln('[APPLICATION METADATA]')
      ..writeln('• App Version   : ${ClinicalConstants.appName} v${ClinicalConstants.appVersion}')
      ..writeln('• Registry      : ${ClinicalConstants.registryVersion}')
      ..writeln('• Developer: ${ClinicalConstants.developerName}')
      ..writeln('==================================================');
    return buf.toString();
  }

  Future<void> _submitFeedback() async {
    if (_isSending) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSending = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final subject = _buildSubject();
    final body = _buildBody();
    final smtpService = ref.read(smtpFeedbackServiceProvider);

    try {
      await smtpService.sendFeedback(subject: subject, body: body);
      if (!mounted) return;
      _subjectCtrl.clear();
      _detailsCtrl.clear();
      setState(() {
        _isSending = false;
        _statusIsError = false;
        _statusMessage =
            'Sent directly to the VAIDYA developer. Thank you for helping improve VAIDYA.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Feedback sent directly to the VAIDYA developer',
          ),
        ),
      );
    } on SmtpException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _statusIsError = true;
        _statusMessage = e.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) return;
      const fallbackMsg =
          'Could not send feedback right now. Please check your connection or use Copy Feedback Text below.';
      setState(() {
        _isSending = false;
        _statusIsError = true;
        _statusMessage = fallbackMsg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(fallbackMsg)),
      );
    }
  }

  Future<void> _copyMessage() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final formatted =
        'Subject: ${_buildSubject()}\n\n${_buildBody()}';
    await Clipboard.setData(ClipboardData(text: formatted));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Feedback text copied to clipboard',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Feedback & Formula Request')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // Info Header Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.infoBgDark
                      : AppColors.medicalTealSoft,
                  borderRadius: AppTheme.cardRadius,
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.mail_outline_rounded,
                      color: isDark
                          ? AppColors.medicalTealDark
                          : AppColors.primaryNavy,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Direct Feedback to Developer (${ClinicalConstants.developerName})',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your feedback, formula request, or clinical advice is sent directly to the VAIDYA developer via encrypted SMTP—no external email app needed.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Feedback Type', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _feedbackTypes.map((type) {
                          final selected = _feedbackType == type;
                          return ChoiceChip(
                            label: Text(type),
                            selected: selected,
                            onSelected: _isSending
                                ? null
                                : (_) => setState(() => _feedbackType = type),
                          );
                        }).toList(growable: false),
                      ),
                      const SizedBox(height: 16),

                      Text('Department / Specialty', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _department,
                        isExpanded: true,
                        items: _departments
                            .map(
                              (d) => DropdownMenuItem<String>(
                                value: d,
                                child: Text(d, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _isSending
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _department = val);
                                }
                              },
                      ),
                      const SizedBox(height: 14),

                      Text(
                        'Your Name / Role (Optional)',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _nameCtrl,
                        enabled: !_isSending,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Dr. Amit Kumar, MD Medicine',
                        ),
                      ),
                      const SizedBox(height: 14),

                      RichText(
                        text: TextSpan(
                          text: 'Subject / Formula Name',
                          style: theme.textTheme.labelLarge,
                          children: const [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _subjectCtrl,
                        enabled: !_isSending,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Add SOFA Score / Suggestion for ICU',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a subject or formula name.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      RichText(
                        text: TextSpan(
                          text: 'Feedback, Formula Details, or Advice',
                          style: theme.textTheme.labelLarge,
                          children: const [
                            TextSpan(
                              text: ' *',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _detailsCtrl,
                        enabled: !_isSending,
                        minLines: 4,
                        maxLines: 8,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText:
                              'Share equation, units, clinical reference/citation, or feedback/advice...',
                          alignLabelWithHint: true,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().length < 5) {
                            return 'Please enter your feedback or formula details.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      if (_statusMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _statusIsError
                                ? (isDark
                                    ? AppColors.dangerBgDark
                                    : AppColors.dangerBgLight)
                                : (isDark
                                    ? AppColors.successBgDark
                                    : AppColors.successBgLight),
                            borderRadius: AppTheme.cardRadius,
                            border: Border.all(
                              color: _statusIsError
                                  ? AppColors.danger
                                  : AppColors.success,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                _statusIsError
                                    ? Icons.error_outline_rounded
                                    : Icons.check_circle_outline_rounded,
                                size: 20,
                                color: _statusIsError
                                    ? AppColors.danger
                                    : AppColors.success,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _statusMessage!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: _statusIsError
                                        ? AppColors.danger
                                        : AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      ElevatedButton.icon(
                        onPressed: _isSending ? null : _submitFeedback,
                        icon: _isSending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          _isSending
                              ? 'Sending Feedback...'
                              : 'Send Feedback Directly',
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _isSending ? null : _copyMessage,
                        icon: const Icon(Icons.copy_outlined, size: 18),
                        label: const Text('Copy Feedback Text'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
