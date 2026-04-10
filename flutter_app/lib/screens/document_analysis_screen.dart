import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_badge.dart';

class DocumentAnalysisScreen extends StatelessWidget {
  const DocumentAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final analysisData = appState.analysisData;

    if (analysisData == null) {
      return const Scaffold(body: Center(child: Text('No analysis data')));
    }

    final negotiableCount =
        analysisData.fees.where((f) => f.isNegotiable).length;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            _buildHeader(context, appState),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Document Info
                  _buildDocumentInfoCard(analysisData),
                  const SizedBox(height: 24),

                  // Smart Tip Summary
                  _buildSmartTipCard(analysisData),
                  const SizedBox(height: 24),

                  // Fee Breakdown
                  Text('Fee Breakdown', style: AppTextStyles.h4),
                  const SizedBox(height: 16),
                  ...analysisData.fees.map((fee) => _FeeCard(fee: fee)),
                  const SizedBox(height: 24),

                  // Summary Stats
                  _buildSavingsCard(analysisData, negotiableCount),
                  const SizedBox(height: 24),

                  // Action Buttons
                  AppButton(
                    text: 'Analyze Another Document',
                    variant: ButtonVariant.primary,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () => appState.startDocumentUpload(),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Save Analysis',
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Share Results',
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 24),

                  // Disclaimer
                  AppCard(
                    backgroundColor: AppColors.muted.withOpacity(0.1),
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Analysis is for informational purposes only. Always review terms carefully with legal counsel if needed.',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                    ),
                  ),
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
        gradient: AppColors.gradientAccent,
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
                onPressed: () => appState.goBack(),
                icon: const Icon(Icons.arrow_back),
                color: AppColors.accentForeground,
              ),
              const SizedBox(width: 8),
              Text(
                'Document Analysis',
                style: AppTextStyles.h4
                    .copyWith(color: AppColors.accentForeground),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Text(
              'Your fee analysis is complete',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.accentForeground.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentInfoCard(AnalysisData analysisData) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.description,
                size: 24, color: AppColors.success),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analysis Complete', style: AppTextStyles.h4),
              Text(analysisData.documentName, style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmartTipCard(AnalysisData analysisData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: AppColors.warning, width: 4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.attach_money, size: 20, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Smart Tip', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                Text(
                  'Several optional fees detected. You could save \$${analysisData.totalSavings.toStringAsFixed(0)} by declining add-ons.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Potential savings: \$${analysisData.totalSavings.toStringAsFixed(0)}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsCard(AnalysisData analysisData, int negotiableCount) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.success.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Savings Opportunity', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '\$${analysisData.totalSavings.toStringAsFixed(0)}',
                      style:
                          AppTextStyles.h3.copyWith(color: AppColors.success),
                    ),
                    Text('Potential Savings', style: AppTextStyles.caption),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text('$negotiableCount', style: AppTextStyles.h3),
                    Text('Negotiable Fees', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeeCard extends StatelessWidget {
  final Fee fee;

  const _FeeCard({required this.fee});

  Color _getBadgeColor() {
    switch (fee.type) {
      case 'required':
        return AppColors.muted;
      case 'optional':
        return AppColors.warning.withOpacity(0.2);
      case 'negotiable':
        return AppColors.accent.withOpacity(0.2);
      default:
        return AppColors.muted;
    }
  }

  Color _getBadgeTextColor() {
    switch (fee.type) {
      case 'required':
        return AppColors.mutedForeground;
      case 'optional':
        return AppColors.warning;
      case 'negotiable':
        return AppColors.accent;
      default:
        return AppColors.mutedForeground;
    }
  }

  IconData _getIcon() {
    if (fee.type == 'required') return Icons.check_circle;
    if (fee.isNegotiable) return Icons.warning_amber;
    return Icons.cancel;
  }

  Color _getIconColor() {
    if (fee.type == 'required') return AppColors.success;
    if (fee.isNegotiable) return AppColors.warning;
    return AppColors.mutedForeground;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(_getIcon(), size: 16, color: _getIconColor()),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fee.name, style: AppTextStyles.labelLarge),
                        Text('\$${fee.amount.toStringAsFixed(0)}',
                            style: AppTextStyles.h4),
                      ],
                    ),
                  ],
                ),
                AppBadge(
                  text: fee.type.toUpperCase(),
                  backgroundColor: _getBadgeColor(),
                  textColor: _getBadgeTextColor(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.muted.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(fee.tip, style: AppTextStyles.caption),
            ),
            if (fee.isNegotiable) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Negotiable',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
