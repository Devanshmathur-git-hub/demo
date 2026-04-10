import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;
  bool _isSuccess = false;
  bool _isSubmitting = false;
  String? _submitError;
  String? _successMessage;

  String? _currentPasswordError;
  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    bool isValid = true;

    setState(() {
      _currentPasswordError = null;
      _newPasswordError = null;
      _confirmPasswordError = null;

      if (_currentPasswordController.text.isEmpty) {
        _currentPasswordError = 'Current password is required';
        isValid = false;
      }

      if (_newPasswordController.text.isEmpty) {
        _newPasswordError = 'New password is required';
        isValid = false;
      } else if (_newPasswordController.text.length < 8) {
        _newPasswordError = 'Password must be at least 8 characters';
        isValid = false;
      }

      if (_confirmPasswordController.text.isEmpty) {
        _confirmPasswordError = 'Please confirm your new password';
        isValid = false;
      } else if (_newPasswordController.text !=
          _confirmPasswordController.text) {
        _confirmPasswordError = 'Passwords do not match';
        isValid = false;
      }
    });

    return isValid;
  }

  Future<void> _handleSubmit() async {
    if (!_validateForm()) return;
    final appState = context.read<AppState>();

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final msg = await appState.changeMyPassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmNewPassword: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (msg == null) {
      setState(() {
        _isSubmitting = false;
        _submitError = appState.authError ?? 'Failed to change password';
      });
      return;
    }

    setState(() {
      _isSubmitting = false;
      _isSuccess = true;
      _successMessage = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    if (_isSuccess) {
      return _buildSuccessScreen(appState);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryHover],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => appState.goBack(),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.primaryForeground,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Change Password',
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.primaryForeground,
                          ),
                        ),
                        Text(
                          'Update your account password',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryForeground.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Security Icon
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.lock,
                            size: 32,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'For your security, please enter your current password before setting a new one.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.mutedForeground,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Current Password Field
                        _buildPasswordField(
                          label: 'Current Password',
                          controller: _currentPasswordController,
                          showPassword: _showCurrentPassword,
                          onToggleVisibility: () {
                            setState(() {
                              _showCurrentPassword = !_showCurrentPassword;
                            });
                          },
                          error: _currentPasswordError,
                          placeholder: 'Enter current password',
                        ),

                        const SizedBox(height: 16),

                        // New Password Field
                        _buildPasswordField(
                          label: 'New Password',
                          controller: _newPasswordController,
                          showPassword: _showNewPassword,
                          onToggleVisibility: () {
                            setState(() {
                              _showNewPassword = !_showNewPassword;
                            });
                          },
                          error: _newPasswordError,
                          placeholder: 'Enter new password',
                          helperText: 'Must be at least 8 characters',
                        ),

                        const SizedBox(height: 16),

                        // Confirm Password Field
                        _buildPasswordField(
                          label: 'Confirm New Password',
                          controller: _confirmPasswordController,
                          showPassword: _showConfirmPassword,
                          onToggleVisibility: () {
                            setState(() {
                              _showConfirmPassword = !_showConfirmPassword;
                            });
                          },
                          error: _confirmPasswordError,
                          placeholder: 'Confirm new password',
                        ),

                        const SizedBox(height: 24),

                        if (_submitError != null) ...[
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
                              _submitError!,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.destructive),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            label: _isSubmitting
                                ? 'Updating...'
                                : 'Update Password',
                            onPressed: _isSubmitting ? null : _handleSubmit,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Security Tips
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: AppColors.muted.withOpacity(0.3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password Tips',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildTip('Use a mix of letters, numbers, and symbols'),
                        _buildTip('Avoid using personal information'),
                        _buildTip("Don't reuse passwords from other accounts"),
                        _buildTip('Consider using a password manager'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen(AppState appState) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryHover],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => appState.goBack(),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.primaryForeground,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Change Password',
                          style: AppTextStyles.h3.copyWith(
                            color: AppColors.primaryForeground,
                          ),
                        ),
                        Text(
                          'Update your account password',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryForeground.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Success Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      size: 40,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Password Updated!',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _successMessage ??
                        'Your password has been changed successfully. Use your new password next time you log in.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'Back to Profile',
                      onPressed: () => appState.goBack(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool showPassword,
    required VoidCallback onToggleVisibility,
    String? error,
    String? placeholder,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          obscureText: !showPassword,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.foreground,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.mutedForeground,
            ),
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            filled: true,
            fillColor: AppColors.muted.withOpacity(0.3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: error != null ? AppColors.destructive : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: error != null ? AppColors.destructive : AppColors.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color:
                    error != null ? AppColors.destructive : AppColors.primary,
              ),
            ),
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              icon: Icon(
                showPassword ? Icons.visibility_off : Icons.visibility,
                color: AppColors.mutedForeground,
                size: 20,
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.destructive,
              ),
            ),
          ),
        if (helperText != null && error == null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              helperText,
              style: AppTextStyles.caption,
            ),
          ),
      ],
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: AppTextStyles.caption,
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}
