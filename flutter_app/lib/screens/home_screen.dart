import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/gradient_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _formatCurrencyInt(int value) {
    final s = value.toString();
    return s.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  String _formatCompactInt(int value) {
    if (value >= 1000000) {
      final v = (value / 1000000);
      final txt = v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
      return '${txt}M+';
    }
    if (value >= 1000) {
      final v = (value / 1000);
      final txt = v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
      return '${txt}k+';
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.user;
    final userName = user?.name ?? 'Sarah';
    final avgSavings = user?.avgSavings ?? 0;
    final carsAnalyzed = user?.carsAnalyzed ?? 0;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Gradient Header
            GradientHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, $userName! 👋',
                            style: AppTextStyles.h3.copyWith(
                              color: AppColors.primaryForeground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready to make a smart car purchase?',
                            style: AppTextStyles.bodySmall.copyWith(
                              color:
                                  AppColors.primaryForeground.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => appState.openProfile(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Center(
                            child: Text('👤', style: TextStyle(fontSize: 20)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Quick Stats
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          value: '\$${_formatCurrencyInt(avgSavings)}',
                          label: 'Avg. Savings',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _StatCard(
                          value: _formatCompactInt(carsAnalyzed),
                          label: 'Cars Analyzed',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Main Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // VIN Scanner Card
                  _PrimaryActionCard(
                    icon: '📷',
                    title: 'Scan VIN Code',
                    description:
                        'Point your camera at the VIN to get instant vehicle insights',
                    buttonText: 'Start VIN Scan',
                    onPressed: () => appState.startVinScan(),
                  ),

                  const SizedBox(height: 16),

                  // Document Scan Card
                  _PrimaryActionCard(
                    icon: '📄',
                    title: 'Document Scan',
                    description:
                        'Scan or upload your document for instant analysis.',
                    buttonText: 'Start Document Scan',
                    onPressed: () => appState.startDocumentUpload(),
                  ),

                  const SizedBox(height: 32),

                  // Other Tools Section
                  Text('Other Tools', style: AppTextStyles.h4),
                  const SizedBox(height: 16),

                  _ToolCard(
                    icon: '📄',
                    iconBgColor: AppColors.success.withOpacity(0.1),
                    title: 'Contract Analysis',
                    description: 'Upload and analyze dealer contracts',
                    buttonText: 'Analyze',
                    onPressed: () => appState.startDocumentUpload(),
                  ),

                  const SizedBox(height: 12),

                  const SizedBox(height: 24),

                  // Trust Section
                  AppCard(
                    backgroundColor: AppColors.muted.withOpacity(0.2),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          '🔒 Your Data is Secure',
                          style: AppTextStyles.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We never share your personal information with dealers or third parties',
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Bottom padding for navigation
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.h3.copyWith(
              color: AppColors.primaryForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primaryForeground.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onPressed;

  const _PrimaryActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.gradientAccent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowLg,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTextStyles.h4.copyWith(
              color: AppColors.accentForeground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.accentForeground.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final String icon;
  final Color iconBgColor;
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onPressed;

  const _ToolCard({
    required this.icon,
    required this.iconBgColor,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          AppButton(
            text: buttonText,
            variant: ButtonVariant.outline,
            size: ButtonSize.small,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
