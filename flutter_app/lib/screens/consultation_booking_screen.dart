import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_badge.dart';
import '../widgets/main_bottom_nav.dart';
import 'checkout_webview.dart';

class ConsultationBookingScreen extends StatefulWidget {
  const ConsultationBookingScreen({super.key});

  @override
  State<ConsultationBookingScreen> createState() =>
      _ConsultationBookingScreenState();
}

class _ConsultationBookingScreenState extends State<ConsultationBookingScreen> {
  String? _selectedTime;
  bool _isProcessing = false;
  String? _error;

  final List<Map<String, dynamic>> _timeSlots = [
    {'id': '1', 'time': 'Today 2:00 PM EST', 'available': true},
    {'id': '2', 'time': 'Today 4:30 PM EST', 'available': true},
    {'id': '3', 'time': 'Tomorrow 10:00 AM EST', 'available': true},
    {'id': '4', 'time': 'Tomorrow 2:00 PM EST', 'available': false},
    {'id': '5', 'time': 'Tomorrow 5:00 PM EST', 'available': true},
  ];

  DateTime _dateForLabel(String label) {
    final now = DateTime.now();
    final lower = label.toLowerCase();
    if (lower.startsWith('tomorrow')) {
      return DateTime(now.year, now.month, now.day)
          .add(const Duration(days: 1));
    }
    return DateTime(now.year, now.month, now.day);
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String _timeFromLabel(String label) {
    // "Today 4:30 PM EST" -> "4:30 PM"
    final cleaned = label.replaceAll('EST', '').trim();
    final parts = cleaned.split(' ');
    final idx = parts.indexWhere(
        (p) => p.toLowerCase() == 'today' || p.toLowerCase() == 'tomorrow');
    if (idx != -1 && parts.length >= idx + 3) {
      return '${parts[idx + 1]} ${parts[idx + 2]}';
    }
    // fallback: last two tokens (e.g. "5:00" "PM")
    if (parts.length >= 2) return '${parts[parts.length - 2]} ${parts.last}';
    return '05:00 PM';
  }

  Future<void> _handleBooking() async {
    if (_selectedTime == null) return;

    final slot = _timeSlots.firstWhere((s) => s['id'] == _selectedTime,
        orElse: () => {});
    final label = (slot['time'] ?? '').toString();

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    final appState = context.read<AppState>();
    final url = await appState.createCheckoutSession(
      date: _formatDate(_dateForLabel(label)),
      time: _timeFromLabel(label),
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutWebViewScreen(
          checkoutUrl: uri.toString(),
          onCancel: () {},
          onSuccess: () {
            // best-effort: move to confirmation screen
            context
                .read<AppState>()
                .navigateTo(AppScreen.consultationConfirmation);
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
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            // Header - Accent Green Gradient
            _buildHeader(context, appState),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Consultation Overview
                  _buildOverviewCard(),
                  const SizedBox(height: 12),

                  // What You'll Get
                  _buildWhatYouGetCard(),
                  const SizedBox(height: 12),

                  // Time Slot Selection
                  _buildTimeSlotCard(),
                  const SizedBox(height: 12),

                  // Vehicle to Discuss
                  _buildVehicleCard(vinData),
                  const SizedBox(height: 12),

                  // Privacy Card
                  _buildPrivacyCard(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: AppColors.border.withOpacity(0.5)),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    text:
                        _isProcessing ? 'Booking...' : 'Book Consultation - \$99',
                    icon: '💳',
                    variant: ButtonVariant.accent,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    isDisabled: _selectedTime == null || _isProcessing,
                    onPressed: _handleBooking,
                  ),
                  const SizedBox(height: 8),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _error != null
                        ? Text(
                            _error!,
                            key: const ValueKey('err'),
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.destructive),
                            textAlign: TextAlign.center,
                          )
                        : (_selectedTime == null)
                            ? Text(
                                'Please select a time slot to continue',
                                key: const ValueKey('help'),
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedForeground),
                                textAlign: TextAlign.center,
                              )
                            : Text(
                                'Secure payment processed by Stripe. You\'ll receive a calendar invite after booking.',
                                key: const ValueKey('ok'),
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.mutedForeground),
                                textAlign: TextAlign.center,
                              ),
                  ),
                ],
              ),
            ),
          ),
          const MainBottomNav(currentIndex: 2),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppState appState) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 16,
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
                icon: const Icon(Icons.close),
                color: AppColors.accentForeground,
                tooltip: 'Close',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Book Consultation',
                  style: AppTextStyles.h4
                      .copyWith(color: AppColors.accentForeground),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.share),
                color: AppColors.accentForeground,
                tooltip: 'Share',
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Get expert guidance on your vehicle purchase',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.accentForeground.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withOpacity(0.05),
            AppColors.accent.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const AppBadge(
            text: 'EXPERT CONSULTATION',
            backgroundColor: AppColors.accent,
            textColor: AppColors.accentForeground,
          ),
          const SizedBox(height: 16),
          Text('5-Minute Expert Review',
              style: AppTextStyles.h3, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Personal guidance from our automotive experts',
              style: AppTextStyles.caption),
          const SizedBox(height: 24),
          Text('\$99',
              style: AppTextStyles.h1.copyWith(color: AppColors.accent)),
          Text('one-time consultation fee', style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildWhatYouGetCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What you'll get:", style: AppTextStyles.h4),
          const SizedBox(height: 20),
          _FeatureRow(
              icon: Icons.people,
              title: 'One-on-One Expert Call',
              description: 'Direct access to our automotive specialists'),
          const SizedBox(height: 16),
          _FeatureRow(
              icon: Icons.description,
              title: 'Contract Review',
              description: 'Walk through your deal in plain English'),
          const SizedBox(height: 16),
          _FeatureRow(
              icon: Icons.check_circle,
              title: 'Personalized Advice',
              description: 'Tailored recommendations for your situation'),
          const SizedBox(height: 16),
          _FeatureRow(
              icon: Icons.star,
              title: 'Negotiation Tips',
              description: 'Insider strategies to save money'),
        ],
      ),
    );
  }

  Widget _buildTimeSlotCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose your time slot:', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          ..._timeSlots.map((slot) {
            final isSelected = _selectedTime == slot['id'];
            final isAvailable = slot['available'] as bool;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: isAvailable
                    ? () => setState(() => _selectedTime = slot['id'])
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.accent.withOpacity(0.1)
                        : !isAvailable
                            ? AppColors.muted.withOpacity(0.2)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.accent
                          : !isAvailable
                              ? AppColors.border.withOpacity(0.5)
                              : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: isSelected
                                ? AppColors.accent
                                : !isAvailable
                                    ? AppColors.mutedForeground
                                    : AppColors.foreground,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            slot['time'],
                            style: AppTextStyles.labelLarge.copyWith(
                              color: isSelected
                                  ? AppColors.accent
                                  : !isAvailable
                                      ? AppColors.mutedForeground
                                      : AppColors.foreground,
                            ),
                          ),
                        ],
                      ),
                      if (!isAvailable)
                        const AppBadge(
                          text: 'Booked',
                          backgroundColor: AppColors.muted,
                          textColor: AppColors.mutedForeground,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(VinData? vinData) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("We'll discuss:", style: AppTextStyles.h4),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.muted.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ((vinData?.vehicle.fullName ?? '').trim().isNotEmpty)
                      ? vinData!.vehicle.fullName
                      : ((vinData?.vin ?? '').trim().isNotEmpty)
                          ? vinData!.vin
                          : '—',
                  style: AppTextStyles.labelLarge,
                ),
                if ((vinData?.vin ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'VIN: ${vinData!.vin}',
                    style:
                        AppTextStyles.caption.copyWith(color: AppColors.mutedForeground),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Deal price: \$${vinData?.dealerPrice.toStringAsFixed(0) ?? '20,500'} • Market range: \$19,800 - \$21,500',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyCard() {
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
              Text('Your Privacy Matters', style: AppTextStyles.labelMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'We keep your vehicle and financial information completely confidential.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureRow(
      {required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.accent),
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
