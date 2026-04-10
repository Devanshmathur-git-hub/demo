import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_badge.dart';
import '../widgets/gradient_header.dart';
import 'checkout_webview.dart';

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  bool _isProcessing = false;
  String? _error;

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _handleUpgrade() async {
    setState(() {
      _isProcessing = true;
      _error = null;
    });

    final appState = context.read<AppState>();
    final url = await appState.createCheckoutSession(
      date: _formatDate(DateTime.now()),
      time: '05:00 PM',
    );

    if (!mounted) return;

    if (url == null) {
      setState(() {
        _isProcessing = false;
        _error = appState.authError ?? 'Failed to create checkout session';
      });
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      setState(() {
        _isProcessing = false;
        _error = 'Invalid checkout URL';
      });
      return;
    }

    if (!mounted) return;
    setState(() => _isProcessing = false);
    // Open Stripe checkout in a WebView so the user can use payment apps / UPI / wallets
    // (and also so it works reliably even when external apps aren't available).
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutWebViewScreen(
          checkoutUrl: uri.toString(),
          onCancel: () {},
          onSuccess: () {
            // Best-effort: move to premium report screen after payment success redirect.
            appState.completePremiumUpgrade();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final vinData = appState.vinData;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            GradientHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => appState.goBack(),
                        icon: const Icon(Icons.arrow_back),
                        color: AppColors.primaryForeground,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Upgrade to Premium',
                        style: AppTextStyles.h4.copyWith(
                          color: AppColors.primaryForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Upgrade Summary Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withOpacity(0.1),
                          AppColors.primary.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        const AppBadge(
                          text: 'PREMIUM ACCESS',
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.primaryForeground,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'SmartSign Premium Report',
                          style: AppTextStyles.h3,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Complete vehicle analysis with AI-powered insights',
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '\$14.89',
                          style: AppTextStyles.h1.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        Text('one-time payment', style: AppTextStyles.caption),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // What's Included
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("What's Included", style: AppTextStyles.h4),
                        const SizedBox(height: 20),
                        _IncludedItem(
                          icon: Icons.history,
                          title: 'Full Vehicle History',
                          description:
                              'Accidents, title status, ownership records',
                        ),
                        _IncludedItem(
                          icon: Icons.description,
                          title: 'AI Contract Analysis',
                          description: '3 document scans included',
                        ),
                        _IncludedItem(
                          icon: Icons.trending_up,
                          title: 'Market Comparisons',
                          description: 'Beyond average pricing',
                        ),
                        _IncludedItem(
                          icon: Icons.lightbulb,
                          title: 'Insider Smart Tips',
                          description: 'Avoid costly mistakes',
                        ),
                        _IncludedItem(
                          icon: Icons.warning_amber,
                          title: 'Hidden Fees Detection',
                          description: 'Reveal dealer add-ons',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Your Vehicle
                  if (vinData != null)
                    AppCard(
                      backgroundColor: AppColors.muted.withOpacity(0.2),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.directions_car,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Your Vehicle', style: AppTextStyles.caption),
                                Text(
                                  vinData.vehicle.fullName.trim().isNotEmpty
                                      ? vinData.vehicle.fullName
                                      : (vinData.vin.trim().isNotEmpty
                                          ? vinData.vin
                                          : '—'),
                                  style: AppTextStyles.labelLarge,
                                ),
                                if (vinData.vin.trim().isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'VIN: ${vinData.vin}',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 32),

                  // Payment Button
                  AppButton(
                    text: _isProcessing
                        ? 'Processing...'
                        : 'Complete Purchase - \$14.89',
                    variant: ButtonVariant.hero,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    isDisabled: _isProcessing,
                    onPressed: _handleUpgrade,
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
                            color: AppColors.destructive.withOpacity(0.3)),
                      ),
                      child: Text(
                        _error!,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.destructive),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Security Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock,
                          size: 14, color: AppColors.mutedForeground),
                      const SizedBox(width: 8),
                      Text(
                        'Secure payment • 256-bit encryption',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncludedItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isLast;

  const _IncludedItem({
    required this.icon,
    required this.title,
    required this.description,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: AppColors.border.withOpacity(0.5),
                ),
              ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.success),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                Text(description, style: AppTextStyles.caption),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle,
            size: 20,
            color: AppColors.success,
          ),
        ],
      ),
    );
  }
}
