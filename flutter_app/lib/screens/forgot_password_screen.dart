import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ForgotPasswordScreen({
    super.key,
    required this.onBack,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _isSuccess = false;
  String? _error;
  String? _message;
  String? _developmentUrl;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final appState = context.read<AppState>();
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final res = await appState.forgotPassword(email: email);
    if (!mounted) return;

    if (res == null) {
      setState(() {
        _isSubmitting = false;
        _error = appState.authError ?? 'Request failed';
      });
      return;
    }

    setState(() {
      _isSubmitting = false;
      _isSuccess = true;
      _message = res.message;
      _developmentUrl = res.developmentUrl;
    });
  }

  Future<void> _handleResend() async {
    if (_emailController.text.trim().isEmpty) return;
    await _handleSubmit();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) {
      return _buildSuccessView();
    }
    return _buildFormView();
  }

  Widget _buildSuccessView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const AppIcon(Icons.arrow_back,
                        color: AppColors.foreground),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Check Your Email',
                    style: AppTextStyles.h4,
                  ),
                ],
              ),

              // Success Content
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success Icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 40,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Email Sent!',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 12),

                    Text(
                      _message ?? "We've sent a password reset link to:",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    Text(
                      _emailController.text,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Info Card
                    AppCard(
                      backgroundColor: AppColors.muted.withOpacity(0.2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.mail_outline,
                            size: 20,
                            color: AppColors.mutedForeground,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Check your inbox',
                                  style: AppTextStyles.labelMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Click the link in the email to reset your password. The link will expire in 24 hours.',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                                if (_developmentUrl != null &&
                                    _developmentUrl!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    'Dev link:',
                                    style: AppTextStyles.labelMedium.copyWith(
                                        color: AppColors.mutedForeground),
                                  ),
                                  const SizedBox(height: 4),
                                  SelectableText(
                                    _developmentUrl!,
                                    style: AppTextStyles.caption
                                        .copyWith(color: AppColors.primary),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Buttons
                    AppButton(
                      label: _isSubmitting ? 'Sending...' : 'Resend Email',
                      onPressed: _isSubmitting ? null : _handleResend,
                      variant: AppButtonVariant.outline,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: 12),

                    AppButton(
                      label: 'Back to Sign In',
                      onPressed: widget.onBack,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: 24),

                    Text(
                      "Didn't receive the email? Check your spam folder or try a different email address.",
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const AppIcon(Icons.arrow_back,
                        color: AppColors.foreground),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Forgot Password',
                    style: AppTextStyles.h4,
                  ),
                ],
              ),

              // Form Content
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Key Icon
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.vpn_key_rounded,
                        size: 40,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Reset Your Password',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 12),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Enter the email address associated with your account and we'll send you a link to reset your password.",
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Email Input
                    AppTextField(
                      controller: _emailController,
                      label: 'Email Address',
                      hintText: 'Enter your email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),

                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.destructive.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.destructive.withOpacity(0.3)),
                        ),
                        child: Text(
                          _error!,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.destructive),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Submit Button
                    AppButton(
                      label: _isSubmitting
                          ? 'Sending Reset Link...'
                          : 'Send Reset Link',
                      onPressed: _isSubmitting || _emailController.text.isEmpty
                          ? null
                          : _handleSubmit,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: 24),

                    // Back to Sign In
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Remember your password?',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mutedForeground,
                          ),
                        ),
                        TextButton(
                          onPressed: widget.onBack,
                          child: Text(
                            'Sign In',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Security Notice
                    AppCard(
                      backgroundColor: AppColors.muted.withOpacity(0.2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('🔒', style: TextStyle(fontSize: 14)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'For security, password reset links expire after 24 hours. Your account information is always protected with 256-bit encryption.',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
