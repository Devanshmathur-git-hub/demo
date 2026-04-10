import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/gradient_header.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

class HelpCenterScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const HelpCenterScreen({super.key, this.onBack});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;
  bool _isSubmitted = false;
  String? _error;
  String? _successMessage;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final appState = context.read<AppState>();
    final msg = await appState.createHelpEntry(
      subject: _subjectController.text.trim(),
      message: _messageController.text.trim(),
    );

    if (!mounted) return;

    if (msg == null) {
      setState(() {
        _isSubmitting = false;
        _error = appState.authError ?? 'Failed to send message';
      });
      return;
    }

    setState(() {
      _isSubmitting = false;
      _isSubmitted = true;
      _successMessage = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubmitted) {
      return Scaffold(
        body: Column(
          children: [
            GradientHeader(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.primaryForeground),
                    onPressed: widget.onBack,
                  ),
                  const SizedBox(width: 8),
                  Text('Help Center',
                      style: AppTextStyles.h3
                          .copyWith(color: AppColors.primaryForeground)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check_circle,
                            color: Colors.green, size: 40),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Message Sent!',
                        style: AppTextStyles.h2
                            .copyWith(color: AppColors.foreground),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _successMessage ??
                            'Thank you for reaching out. Our support team will get back to you within 24-48 hours.',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.mutedForeground),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      AppButton(
                        label: 'Back to Settings',
                        onPressed: widget.onBack,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: AppColors.primaryForeground),
                  onPressed: widget.onBack,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Help Center',
                        style: AppTextStyles.h3
                            .copyWith(color: AppColors.primaryForeground)),
                    Text(
                      'Get help and support',
                      style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryForeground.withOpacity(0.8)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Form
                  Text('Send us a Message',
                      style: AppTextStyles.h4
                          .copyWith(color: AppColors.foreground)),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Subject',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.foreground)),
                          const SizedBox(height: 8),
                          AppTextField(
                            controller: _subjectController,
                            hintText: 'What do you need help with?',
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a subject';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          Text('Message',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(color: AppColors.foreground)),
                          const SizedBox(height: 8),
                          AppTextField(
                            controller: _messageController,
                            hintText:
                                'Describe your issue or question in detail...',
                            maxLines: 6,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a message';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            label:
                                _isSubmitting ? 'Sending...' : 'Send Message',
                            onPressed: _isSubmitting ? null : _handleSubmit,
                            icon: _isSubmitting ? null : Icons.send,
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.destructive.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        AppColors.destructive.withOpacity(0.3)),
                              ),
                              child: Text(
                                _error!,
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.destructive),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Contact Info
                  AppCard(
                    child: Center(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.mutedForeground),
                          children: [
                            const TextSpan(text: 'You can also reach us at '),
                            TextSpan(
                              text: 'support@smartbuyguide.com',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100), // Bottom padding for navigation
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// (removed unused _QuickHelpCard)
