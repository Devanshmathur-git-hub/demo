import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_badge.dart';

class PremiumReportScreen extends StatelessWidget {
  const PremiumReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final vinData = appState.vinData;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header - Success Green Gradient
            _buildHeader(context, appState),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Success Message
                  _buildSuccessCard(),
                  const SizedBox(height: 24),

                  // Contract Analysis CTA
                  AppButton(
                    text: 'Click for Contract Analysis',
                    icon: '📄',
                    variant: ButtonVariant.accent,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () => appState.startDocumentUpload(),
                  ),
                  const SizedBox(height: 24),

                  // Vehicle Overview
                  _buildVehicleOverview(vinData),
                  const SizedBox(height: 24),

                  // Vehicle History
                  _buildVehicleHistory(),
                  const SizedBox(height: 24),

                  // Hidden Fees Analysis
                  _buildHiddenFeesAnalysis(),
                  const SizedBox(height: 24),

                  // Smart Tips
                  _buildSmartTips(),
                  const SizedBox(height: 24),

                  // Action Buttons
                  AppButton(
                    text: 'Scan Another Vehicle',
                    variant: ButtonVariant.primary,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () => appState.startVinScan(),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Download Full Report (PDF)',
                    icon: '📥',
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 24),

                  // Support Footer
                  _buildSupportFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppState appState) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24,
        right: 24,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success, Color(0xFF5ACC94)],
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => appState.goBack(),
                    icon: const Icon(Icons.arrow_back),
                    color: AppColors.successForeground,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Premium Report',
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.successForeground,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.share),
                    color: AppColors.successForeground,
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    color: AppColors.successForeground,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Text(
              'Complete SmartSign analysis unlocked',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.successForeground.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.05),
            AppColors.success.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle,
                color: AppColors.success, size: 32),
          ),
          const SizedBox(height: 12),
          Text('Premium Report Unlocked!', style: AppTextStyles.h4),
          const SizedBox(height: 8),
          Text(
            'You now have access to the complete vehicle analysis',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleOverview(VinData? vinData) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Vehicle Overview', style: AppTextStyles.h4),
              const AppBadge(
                text: 'PREMIUM',
                backgroundColor: AppColors.success,
                textColor: AppColors.successForeground,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.directions_car,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vinData?.vehicle.fullName ?? '2023 Toyota Camry SE',
                      style: AppTextStyles.labelLarge),
                  Text('VIN: ${vinData?.vin ?? '1HGBH41JXMN109186'}',
                      style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.muted.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text('Dealer Price', style: AppTextStyles.caption),
                      Text(
                          '\$${vinData?.dealerPrice.toStringAsFixed(0) ?? '20,500'}',
                          style: AppTextStyles.h4),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.muted.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text('Market Value', style: AppTextStyles.caption),
                      Text('\$19,800 - \$21,500',
                          style: AppTextStyles.labelLarge),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleHistory() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Complete Vehicle History', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          _HistoryItem(
            icon: Icons.check_circle,
            iconColor: AppColors.success,
            title: 'Clean Title',
            description: 'No liens, salvage, or flood damage reported',
          ),
          const SizedBox(height: 16),
          _HistoryItem(
            icon: Icons.check_circle,
            iconColor: AppColors.success,
            title: '2 Previous Owners',
            description: 'Well maintained with regular service records',
          ),
          const SizedBox(height: 16),
          _HistoryItem(
            icon: Icons.warning_amber,
            iconColor: AppColors.warning,
            title: '1 Minor Accident',
            description: 'Rear bumper damage in 2022, professionally repaired',
          ),
        ],
      ),
    );
  }

  Widget _buildHiddenFeesAnalysis() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hidden Fees Analysis', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.destructive.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.destructive.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.warning_amber,
                        size: 16, color: AppColors.destructive),
                    const SizedBox(width: 8),
                    Text('Potential Add-On Alert',
                        style: AppTextStyles.labelMedium
                            .copyWith(color: AppColors.destructive)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'This dealer typically adds \$2,400 in unnecessary add-ons. Common ones include extended warranties, paint protection, and gap insurance.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.warning.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.trending_up,
                        size: 16, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Text('Documentation Fee',
                        style: AppTextStyles.labelMedium
                            .copyWith(color: AppColors.warning)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Expected doc fee: \$499. This is above average for your area (\$350).',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartTips() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Insider Smart Tips', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          _SmartTipItem(
            title: 'Negotiation Strategy',
            description:
                'Start your offer at \$18,500. This dealer accepts counteroffers 80% of the time.',
          ),
          const SizedBox(height: 16),
          _SmartTipItem(
            title: 'Best Time to Buy',
            description:
                'End of month/quarter approaches. Dealership may be more flexible on price.',
          ),
          const SizedBox(height: 16),
          _SmartTipItem(
            title: 'Financing Tip',
            description:
                'Your credit profile may qualify for 3.9% APR with other lenders vs dealer\'s likely 5.9%.',
          ),
        ],
      ),
    );
  }

  Widget _buildSupportFooter() {
    return AppCard(
      backgroundColor: AppColors.muted.withOpacity(0.1),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield,
                  size: 16, color: AppColors.mutedForeground),
              const SizedBox(width: 8),
              Text('Report Guarantee', style: AppTextStyles.labelMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'If you\'re not satisfied with your purchase decision, contact us within 30 days for a full refund.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;

  const _HistoryItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.labelLarge),
              Text(description, style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}

class _SmartTipItem extends StatelessWidget {
  final String title;
  final String description;

  const _SmartTipItem({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.star, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.labelLarge),
              Text(description, style: AppTextStyles.caption),
            ],
          ),
        ),
      ],
    );
  }
}
