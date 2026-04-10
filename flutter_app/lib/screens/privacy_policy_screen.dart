import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_card.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PrivacyPolicyScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 24,
              right: 24,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryHover],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.primaryForeground,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Privacy Policy',
                          style: AppTextStyles.h4.copyWith(
                            color: AppColors.primaryForeground,
                          ),
                        ),
                        Text(
                          'Last updated: January 2024',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryForeground.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.shield,
                          size: 24, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Your Privacy Matters',
                                style: AppTextStyles.labelLarge),
                            const SizedBox(height: 4),
                            Text(
                              'SmartSign & SmartBuy is committed to protecting your privacy.',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection('1. Information We Collect',
                    'We collect information you provide directly, including your name, email address, phone number, and vehicle information when you use our VIN scanning and document analysis services.'),
                _buildSection('2. How We Use Your Information',
                    'Your information is used to provide our services, including vehicle price analysis, document fee detection, and expert consultations. We may also use it to improve our services and communicate important updates.'),
                _buildSection('3. Data Security',
                    'We implement industry-standard security measures to protect your data. All sensitive information is encrypted in transit and at rest.'),
                _buildSection('4. Third-Party Services',
                    'We may use third-party services for payment processing and analytics. These partners are bound by strict confidentiality agreements.'),
                _buildSection('5. Your Rights',
                    'You have the right to access, correct, or delete your personal data. You can also request a copy of all data we hold about you.'),
                _buildSection('6. Data Retention',
                    'We retain your data for as long as your account is active or as needed to provide services. You can request deletion at any time through the app settings.'),
                _buildSection('7. Contact Us',
                    'If you have questions about this privacy policy, contact us at privacy@smartsign.com or through our Help Center.'),
                const SizedBox(height: 24),
                AppCard(
                  backgroundColor: AppColors.muted.withOpacity(0.2),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'By using SmartSign & SmartBuy, you agree to this privacy policy. We may update this policy periodically and will notify you of significant changes.',
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          Text(content,
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.mutedForeground)),
        ],
      ),
    );
  }
}
