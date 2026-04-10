import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_card.dart';
import 'checkout_webview.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header (match /mobile)
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              left: 24,
              right: 24,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryHover],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: AppTextStyles.h2
                      .copyWith(color: AppColors.primaryForeground),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage your preferences',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primaryForeground.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              children: [
                Text('Account', style: AppTextStyles.h4),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ActionRow(
                        title: 'Profile',
                        subtitle: 'Manage your profile information',
                        onTap: () => appState.openProfile(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Support', style: AppTextStyles.h4),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ActionRow(
                        title: 'Help Center',
                        subtitle: 'Get help and support',
                        onTap: () => appState.navigateTo(AppScreen.helpCenter),
                      ),
                      const SizedBox(height: 16),
                      _ActionRow(
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        onTap: () =>
                            appState.navigateTo(AppScreen.privacyPolicy),
                      ),
                      const SizedBox(height: 16),
                      Container(
                          height: 1, color: AppColors.border.withOpacity(0.7)),
                      const SizedBox(height: 16),
                      _ActionRow(
                        title: 'Terms of Service',
                        subtitle: 'Read our terms of service',
                        onTap: () =>
                            appState.navigateTo(AppScreen.termsConditions),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _ButtonRow(
                        label: 'Sign Out',
                        onTap: () => _showLogoutDialog(context, appState),
                        variant: _ButtonRowVariant.outline,
                      ),
                      const SizedBox(height: 12),
                      _ButtonRow(
                        label: 'Delete Account',
                        onTap: () =>
                            _showDeleteAccountDialog(context, appState),
                        variant: _ButtonRowVariant.destructive,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    'Dealyn v1.0.0',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.mutedForeground),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Sign Out', style: AppTextStyles.h4),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.labelMedium),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              appState.logout();
            },
            child: Text(
              'Sign Out',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.destructive),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Delete Account', style: AppTextStyles.h4),
        content: Text(
          'This action cannot be undone. All your data will be permanently deleted.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.labelMedium),
          ),
          TextButton(
            onPressed: () {
              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);
              nav.pop();
              Future<void>(() async {
                final uid = (appState.userId ?? '').trim();
                if (uid.isEmpty) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Please sign in again to delete your account.'),
                    ),
                  );
                  return;
                }
                final uri = Uri.parse('https://www.dealynapp.com/delete-account')
                    .replace(queryParameters: {'id': uid});
                // Open inside the app (WebView) instead of external browser.
                // User still completes the flow on the web endpoint.
                // After completion, they can close the WebView.
                if (!context.mounted) return;
                // Use root navigator so WebView sits above the shell and pops reliably.
                Navigator.of(context, rootNavigator: true).push(
                  MaterialPageRoute(
                    builder: (_) => CheckoutWebViewScreen(
                      checkoutUrl: uri.toString(),
                      title: 'Delete Account',
                      popOnSuccess: true,
                      successSubstrings: const [
                        'success',
                        'confirmed',
                        'deleted',
                        'complete',
                        'thank',
                        'removed',
                        'account-deleted',
                      ],
                      onSuccess: () => appState.logoutToLogin(),
                      onDeleteAccountWebAction: () => appState.logoutToLogin(),
                      onCancel: () {},
                    ),
                  ),
                );
              });
            },
            child: Text(
              'Delete Account',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.destructive),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelLarge),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.mutedForeground)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}

enum _ButtonRowVariant { outline, destructive }

class _ButtonRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final _ButtonRowVariant variant;

  const _ButtonRow({
    required this.label,
    required this.onTap,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    final isDestructive = variant == _ButtonRowVariant.destructive;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppColors.destructive.withOpacity(0.12)
              : Colors.transparent,
          border: Border.all(
              color: isDestructive
                  ? AppColors.destructive.withOpacity(0.5)
                  : AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: isDestructive ? AppColors.destructive : AppColors.foreground,
          ),
        ),
      ),
    );
  }
}
