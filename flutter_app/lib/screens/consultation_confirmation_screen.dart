import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class ConsultationConfirmationScreen extends StatelessWidget {
  const ConsultationConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final vinData = appState.vinData;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header - Success Green
            _buildHeader(context, appState),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Success Message
                  _buildSuccessCard(),
                  const SizedBox(height: 24),

                  // Appointment Details
                  _buildAppointmentCard(),
                  const SizedBox(height: 24),

                  // Vehicle to Discuss
                  _buildVehicleCard(vinData),
                  const SizedBox(height: 24),

                  // What to Expect
                  _buildExpectationsCard(),
                  const SizedBox(height: 24),

                  // Contact Info
                  _buildContactCard(),
                  const SizedBox(height: 24),

                  // Action Buttons
                  AppButton(
                    text: 'View My Consultations',
                    variant: ButtonVariant.primary,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () =>
                        appState.navigateTo(AppScreen.consultations),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Back to Home',
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () => appState.navigateToHome(),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    text: 'Add to Calendar',
                    variant: ButtonVariant.ghost,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 24),

                  // Support Footer
                  AppCard(
                    backgroundColor: AppColors.muted.withOpacity(0.1),
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Need to reschedule? Contact us at support@smartsign.com or (555) 123-4567',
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
        gradient:
            LinearGradient(colors: [AppColors.success, Color(0xFF5ACC94)]),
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
                color: AppColors.successForeground,
              ),
              const SizedBox(width: 8),
              Text(
                'Consultation Booked',
                style: AppTextStyles.h4
                    .copyWith(color: AppColors.successForeground),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Text(
              'Your expert consultation is confirmed',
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
            AppColors.success.withOpacity(0.1)
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 48),
          const SizedBox(height: 12),
          Text('Consultation Confirmed!', style: AppTextStyles.h4),
          const SizedBox(height: 8),
          Text("We'll call you at your scheduled time",
              style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Appointment', style: AppTextStyles.h4),
          const SizedBox(height: 20),
          _AppointmentRow(
              icon: Icons.calendar_today,
              title: 'Today, March 15th',
              subtitle: '2:00 PM EST'),
          const SizedBox(height: 16),
          _AppointmentRow(
              icon: Icons.access_time,
              title: 'Duration: 5-10 minutes',
              subtitle: 'Focused consultation call'),
          const SizedBox(height: 16),
          _AppointmentRow(
              icon: Icons.people,
              title: 'Expert: Sarah Mitchell',
              subtitle: 'Automotive Specialist, 8+ years experience'),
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
          Text("We'll discuss your vehicle:", style: AppTextStyles.h4),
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
                Row(
                  children: [
                    const Icon(Icons.description,
                        size: 20, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            vinData?.vehicle.fullName ?? '2023 Toyota Camry SE',
                            style: AppTextStyles.labelLarge),
                        Text('VIN: ${vinData?.vin ?? '1HGBH41JXMN109186'}',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dealer Price', style: AppTextStyles.helper),
                          Text(
                              '\$${vinData?.dealerPrice.toStringAsFixed(0) ?? '20,500'}',
                              style: AppTextStyles.labelLarge),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Market Range', style: AppTextStyles.helper),
                          Text('\$19,800 - \$21,500',
                              style: AppTextStyles.labelLarge),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpectationsCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What to expect:', style: AppTextStyles.h4),
          const SizedBox(height: 16),
          _ExpectationItem(text: 'Review your deal and contract terms'),
          const SizedBox(height: 12),
          _ExpectationItem(text: 'Get personalized negotiation strategies'),
          const SizedBox(height: 12),
          _ExpectationItem(text: 'Identify potential red flags or hidden fees'),
          const SizedBox(height: 12),
          _ExpectationItem(text: 'Q&A session for your specific concerns'),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Important:', style: AppTextStyles.h4),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.phone, size: 16, color: AppColors.primary),
              const SizedBox(width: 12),
              Text("We'll call you at (555) 123-4567",
                  style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.email, size: 16, color: AppColors.primary),
              const SizedBox(width: 12),
              Text('Calendar invite sent to your email',
                  style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.warning.withOpacity(0.2)),
            ),
            child: Text(
              'Please have your contract ready to review together!',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AppointmentRow(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.labelLarge),
            Text(subtitle, style: AppTextStyles.caption),
          ],
        ),
      ],
    );
  }
}

class _ExpectationItem extends StatelessWidget {
  final String text;

  const _ExpectationItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle, size: 16, color: AppColors.success),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
      ],
    );
  }
}
