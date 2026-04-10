import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_card.dart';

class TermsConditionsScreen extends StatelessWidget {
  final VoidCallback onBack;

  const TermsConditionsScreen({super.key, required this.onBack});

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
                          'Terms of Service',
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
                      const Icon(Icons.description,
                          size: 24, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Terms of Use',
                                style: AppTextStyles.labelLarge),
                            const SizedBox(height: 4),
                            Text(
                              'Please read these terms carefully before using SmartSign & SmartBuy services.',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _buildSection('1. Acceptance of Terms',
                    'By accessing or using our services, you agree to be bound by these Terms of Service and our Privacy Policy.'),
                _buildSection('2. Service Description',
                    'SmartSign & SmartBuy provides vehicle price comparison (SmartBuy), document analysis for fee detection (SmartSign), and expert consultation services for car buyers.'),
                _buildSection('3. User Responsibilities',
                    'You are responsible for maintaining the confidentiality of your account, providing accurate information, and using the service in compliance with all applicable laws.'),
                _buildSection('4. Payment Terms',
                    'Premium features require payment. Consultation fees (\$99) are charged at the time of booking. Premium analysis upgrade (\$14.89) is a one-time payment per vehicle.'),
                _buildSection('5. Refund Policy',
                    'Consultations cancelled more than 24 hours in advance are eligible for a full refund. Premium analysis upgrades are non-refundable once the report is generated.'),
                _buildSection('6. Disclaimer',
                    'Our analysis and advice are for informational purposes only. Final purchasing decisions are your responsibility. We do not guarantee specific savings or outcomes.'),
                _buildSection('7. Limitation of Liability',
                    'SmartSign & SmartBuy shall not be liable for any indirect, incidental, or consequential damages arising from your use of our services.'),
                _buildSection('8. Modifications',
                    'We reserve the right to modify these terms at any time. Continued use of the service after changes constitutes acceptance of the new terms.'),
                _buildSection('9. Contact',
                    'For questions about these terms, contact us at legal@smartsign.com or through our Help Center.'),
                const SizedBox(height: 24),
                AppCard(
                  backgroundColor: AppColors.muted.withOpacity(0.2),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'By using SmartSign & SmartBuy, you acknowledge that you have read, understood, and agree to these Terms of Service.',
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
