import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_badge.dart';
import '../widgets/gradient_header.dart';
import '../widgets/main_bottom_nav.dart';

class VinResultScreen extends StatelessWidget {
  const VinResultScreen({super.key});

  double _double(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0.0;
  }

  Map<String, dynamic>? _map(dynamic v) =>
      (v is Map) ? Map<String, dynamic>.from(v) : null;

  Map<String, dynamic>? _deepVinSpec(Map<String, dynamic> raw) {
    // Handles shapes like:
    // { result: { vinSpec: {...} } }
    // { data: { result: { vinSpec: {...} } } }
    // { data: { vinSpec: {...} } }
    Map<String, dynamic>? m(dynamic v) => _map(v);
    final result = m(raw['result']);
    final data = m(raw['data']);
    final dataResult = m(data?['result']);

    final direct = m(raw['vinSpec']) ??
        m(raw['vin_spec']) ??
        m(result?['vinSpec']) ??
        m(result?['vin_spec']) ??
        m(data?['vinSpec']) ??
        m(data?['vin_spec']) ??
        m(dataResult?['vinSpec']) ??
        m(dataResult?['vin_spec']);
    if (direct != null) return direct;

    // Final fallback: recursively search anywhere in the response.
    Map<String, dynamic>? found;
    void walk(dynamic v) {
      if (found != null || v == null) return;
      if (v is Map) {
        final mm = Map<String, dynamic>.from(v);
        final vs = m(mm['vinSpec']) ?? m(mm['vin_spec']);
        if (vs != null) {
          found = vs;
          return;
        }
        for (final e in mm.values) {
          walk(e);
          if (found != null) return;
        }
      } else if (v is List) {
        for (final e in v) {
          walk(e);
          if (found != null) return;
        }
      }
    }

    walk(raw);
    return found;
  }

  double _moneyToDouble(dynamic v) {
    if (v is num) return v.toDouble();
    final s = (v ?? '').toString();
    // "$41,900 USD" -> "41900"
    final cleaned = s.replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  String _cleanPart(dynamic v) {
    final s = (v ?? '').toString().trim();
    if (s.isEmpty) return '';
    if (s == '—' || s == '-' || s == '--') return '';
    return s;
  }

  String _currency(double v) {
    final s = v.toStringAsFixed(0);
    final withCommas = s.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '\$$withCommas';
  }

  _DealRating _getDealRating(
      {required double dealerPrice, required double marketPrice}) {
    if (dealerPrice <= 0 || marketPrice <= 0) {
      return _DealRating(
        text: '—',
        icon: '■',
        textColor: AppColors.mutedForeground,
        bgColor: AppColors.muted.withOpacity(0.15),
      );
    }
    final diff = (dealerPrice - marketPrice) / marketPrice;
    if (diff <= -0.03) {
      return _DealRating(
        text: 'Good Deal',
        icon: '✓',
        textColor: AppColors.success,
        bgColor: AppColors.success.withOpacity(0.12),
      );
    }
    if (diff <= 0.03) {
      return _DealRating(
        text: 'Fair Deal',
        icon: '■',
        textColor: AppColors.warning,
        bgColor: AppColors.warning.withOpacity(0.12),
      );
    }
    return _DealRating(
      text: 'Bad Deal',
      icon: '■',
      textColor: AppColors.destructive,
      bgColor: AppColors.destructive.withOpacity(0.12),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final vinData = appState.vinData;

    if (vinData == null) {
      return const Scaffold(body: Center(child: Text('No data')));
    }

    final raw = vinData.raw;
    final vinSpec = _deepVinSpec(raw);
    final result = _map(raw['result']) ?? _map(_map(raw['data'])?['result']);

    final msrpRaw = vinSpec?['msrp'];
    final invoiceRaw = vinSpec?['invoice'];
    final msrp = _moneyToDouble(msrpRaw);
    final invoice = _moneyToDouble(invoiceRaw);

    final hasRange = msrp > 0 && invoice > 0;
    final savings = hasRange ? (msrp - invoice) : 0.0;

    // keep legacy marketPrice around for deal-rating fallback (if backend still sends it)
    final marketPrice = (vinData.marketPrice > 0)
        ? vinData.marketPrice
        : _double(raw['marketPrice'] ??
            raw['market_price'] ??
            raw['market_average']);
    final dealerPrice = vinData.dealerPrice;
    final smartTip = vinData.smartTip.trim().isNotEmpty
        ? vinData.smartTip
        : (raw['smartTip'] ?? raw['smart_tip'] ?? '').toString();

    final dealRating = _getDealRating(
      dealerPrice: dealerPrice,
      marketPrice: hasRange ? msrp : marketPrice,
    );

    final make = _cleanPart(vinSpec?['make'] ?? vinData.vehicle.make);
    final model = _cleanPart(vinSpec?['model'] ?? vinData.vehicle.model);
    final style = _cleanPart(vinSpec?['style'] ?? '');
    final titleLine = [
      make,
      model,
      style,
    ].where((e) => e.isNotEmpty).join(' ');

    final trim = (vinSpec?['trim'] ?? vinData.vehicle.trim).toString().trim();
    final engine = (vinSpec?['engine'] ?? '').toString().trim();
    final year = (vinSpec?['year'] ?? vinData.vehicle.year).toString().trim();
    final madeIn = (vinSpec?['madeIn'] ?? vinSpec?['made_in'] ?? '').toString().trim();
    final auctionHistoryRecords =
        (result?['auctionHistoryRecords'] ?? raw['auctionHistoryRecords'])
            ?.toString()
            .trim();
    final damagesCount =
        (result?['damagesCount'] ?? raw['damagesCount'])?.toString().trim();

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
                        'VIN Scan Results',
                        style: AppTextStyles.h4.copyWith(
                          color: AppColors.primaryForeground,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: Text(
                      'Your free report is ready - upgrade for the complete picture',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryForeground.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Basic report (Free)
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Basic VIN Report (Free)',
                                style: AppTextStyles.h4),
                            const AppBadge(
                              text: 'FREE',
                              backgroundColor: Color(0x1A6DD5A0),
                              textColor: AppColors.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Icon(Icons.directions_car,
                                color: AppColors.primary, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    titleLine.isNotEmpty
                                        ? titleLine
                                        : (vinData.vin.trim().isNotEmpty
                                            ? vinData.vin
                                            : 'Vehicle'),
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
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.muted.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _kvRow(
                                  'Dealer Price',
                                  dealerPrice > 0
                                      ? _currency(dealerPrice)
                                      : '—'),
                              const SizedBox(height: 10),
                              _kvRow(
                                  'Market Range',
                                  hasRange
                                      ? '${vinSpec?['msrp'] ?? _currency(msrp)} - ${vinSpec?['invoice'] ?? _currency(invoice)}'
                                      : '—'),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Your Savings',
                                        style: AppTextStyles.labelMedium),
                                    Text(
                                      savings != 0 ? _currency(savings.abs())
                                          : '—',
                                      style: AppTextStyles.labelLarge.copyWith(
                                        color: savings >= 0
                                            ? AppColors.success
                                            : AppColors.destructive,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (trim.isNotEmpty ||
                                  engine.isNotEmpty ||
                                  year.isNotEmpty ||
                                  madeIn.isNotEmpty ||
                                  (auctionHistoryRecords ?? '').isNotEmpty ||
                                  (damagesCount ?? '').isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    children: [
                                      if (trim.isNotEmpty)
                                        _kvRow('Trim', trim),
                                      if (trim.isNotEmpty &&
                                          engine.isNotEmpty)
                                        const SizedBox(height: 8),
                                      if (engine.isNotEmpty)
                                        _kvRow('Engine', engine),
                                      if ((trim.isNotEmpty ||
                                              engine.isNotEmpty) &&
                                          (year.isNotEmpty ||
                                              madeIn.isNotEmpty))
                                        const SizedBox(height: 8),
                                      if (year.isNotEmpty) _kvRow('Year', year),
                                      if (year.isNotEmpty &&
                                          madeIn.isNotEmpty)
                                        const SizedBox(height: 8),
                                      if (madeIn.isNotEmpty)
                                        _kvRow('Made In', madeIn),
                                      if ((auctionHistoryRecords ?? '')
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        _kvRow('Auction History',
                                            auctionHistoryRecords!),
                                      ],
                                      if ((damagesCount ?? '').isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        _kvRow(
                                            'Damages', damagesCount!),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Deal Rating',
                                      style: AppTextStyles.caption),
                                  Row(
                                    children: [
                                      Text(dealRating.icon,
                                          style: const TextStyle(fontSize: 14)),
                                      const SizedBox(width: 8),
                                      AppBadge(
                                        text: dealRating.text,
                                        backgroundColor: dealRating.bgColor,
                                        textColor: dealRating.textColor,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (smartTip.trim().isNotEmpty)
                          _InfoRow(
                            icon: Icons.lightbulb,
                            iconColor: AppColors.accent,
                            title: 'Smart Tip',
                            value: smartTip,
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Premium CTA (product copy)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withOpacity(0.05),
                          AppColors.primary.withOpacity(0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.primary.withOpacity(0.22)),
                    ),
                    child: Column(
                      children: [
                        Text('Unlock the Full SmartSign Advantage',
                            style: AppTextStyles.h4,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text('Get the complete picture before you buy.',
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 18),
                        ...[
                          'Full vehicle history report (powered by ClearVin)',
                          'AI-powered contract analysis (3 document scans included)',
                          'Transparent market comparisons beyond averages',
                          'Insider smart tips to avoid costly mistakes',
                        ].map((t) => _FeatureItem(text: t)),
                        const SizedBox(height: 18),
                        Text('Just \$14.89', style: AppTextStyles.price),
                        Text('one-time', style: AppTextStyles.caption),
                        const SizedBox(height: 14),
                        AppButton(
                          text: 'Unlock Full Report + SmartSign',
                          variant: ButtonVariant.primary,
                          size: ButtonSize.large,
                          isFullWidth: true,
                          onPressed: () => appState.upgradeToPremium(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Consultation CTA (like screenshot)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Want personal guidance?',
                            style: AppTextStyles.h4,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text(
                          'Book a 1-on-1 expert consultation for negotiation and buying support.',
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        _FeatureItem(text: 'Quick, on-call Q&A session'),
                        _FeatureItem(
                            text:
                                'Walk through your contract in plain English'),
                        _FeatureItem(
                            text: 'Get clarity before making a decision'),
                        const SizedBox(height: 14),
                        Text('\$99', style: AppTextStyles.price),
                        const SizedBox(height: 12),
                        AppButton(
                          text: 'Book Consultation (\$99)',
                          variant: ButtonVariant.primary,
                          size: ButtonSize.large,
                          isFullWidth: true,
                          onPressed: () => appState.startConsultationBooking(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  AppButton(
                    text: 'Scan Another Vehicle',
                    variant: ButtonVariant.outline,
                    size: ButtonSize.large,
                    isFullWidth: true,
                    onPressed: () => appState.startVinScan(),
                  ),

                  const SizedBox(height: 10),
                  Text(
                    'For data & secure',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.mutedForeground),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MainBottomNav(currentIndex: 0),
    );
  }
}

Widget _kvRow(String k, String v) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(k,
          style:
              AppTextStyles.caption.copyWith(color: AppColors.mutedForeground)),
      Text(v, style: AppTextStyles.labelMedium),
    ],
  );
}

class _DealRating {
  final String text;
  final String icon;
  final Color textColor;
  final Color bgColor;
  _DealRating(
      {required this.text,
      required this.icon,
      required this.textColor,
      required this.bgColor});
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;

  const _InfoRow(
      {required this.icon,
      required this.iconColor,
      required this.title,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.labelMedium),
              const SizedBox(height: 2),
              Text(value,
                  style: AppTextStyles.caption
                      .copyWith(color: AppColors.mutedForeground)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String text;
  const _FeatureItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.success),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}
