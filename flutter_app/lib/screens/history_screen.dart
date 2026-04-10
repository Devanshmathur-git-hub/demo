import 'package:flutter/material.dart';
import 'dart:convert';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_card.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/vin_scan_service.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final Function(Map<String, String>)? onViewDetail;

  const HistoryScreen({super.key, this.onBack, this.onViewDetail});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _loaded = false;

  Map<String, dynamic>? _map(dynamic v) =>
      (v is Map) ? Map<String, dynamic>.from(v) : null;

  Map<String, dynamic> _decodeJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return const <String, dynamic>{};
  }

  Map<String, dynamic>? _findVinSpec(dynamic root) {
    Map<String, dynamic>? found;
    void walk(dynamic v) {
      if (found != null || v == null) return;
      if (v is Map) {
        final mm = Map<String, dynamic>.from(v);
        final vs = _map(mm['vinSpec']) ?? _map(mm['vin_spec']);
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

    walk(root);
    return found;
  }

  String _clean(dynamic v) {
    final s = (v ?? '').toString().trim();
    if (s.isEmpty) return '';
    if (s == '—' || s == '-' || s == '--') return '';
    return s;
  }

  String _carNameFromScan(VinScanRecord scan) {
    final payload = _decodeJson(scan.responseJson);
    final vinSpec = _findVinSpec(payload);
    final year = _clean(vinSpec?['year']);
    final make = _clean(vinSpec?['make']);
    final model = _clean(vinSpec?['model']);
    final style = _clean(vinSpec?['style']);

    final name = [year, make, model, style].where((e) => e.isNotEmpty).join(' ');
    return name.isNotEmpty ? name : scan.vinNumber;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    if (!_loaded && appState.isLoggedIn) {
      _loaded = true;
      // fire and forget
      Future.microtask(() => appState.loadVinScansForCurrentUser());
    }

    return Scaffold(
      backgroundColor: AppColors.background,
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
                Row(
                  children: [
                    if (widget.onBack != null) ...[
                      InkWell(
                        onTap: widget.onBack,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.arrow_back,
                              color: AppColors.primaryForeground, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Analysis History',
                            style: AppTextStyles.h2
                                .copyWith(color: AppColors.primaryForeground),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your recent vehicle analyses',
                            style: AppTextStyles.bodySmall.copyWith(
                              color:
                                  AppColors.primaryForeground.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (!appState.isLoggedIn) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Sign in to view your VIN scan history.',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.mutedForeground),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (appState.vinScansLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (appState.vinScansError != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            appState.vinScansError!,
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.destructive),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () =>
                                appState.loadVinScansForCurrentUser(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final scans = appState.vinScans;
                if (scans.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No VIN scans yet.',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.mutedForeground),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: scans.length,
                  itemBuilder: (context, index) {
                    final scan = scans[index];

                    void openDetail() {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HistoryDetailScreen(scanId: scan.id),
                        ),
                      );
                    }

                    final iconBg = AppColors.accent.withOpacity(0.10);
                    return AppCard(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: iconBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text('📷',
                                        style: TextStyle(fontSize: 18)),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _carNameFromScan(scan),
                                        style: AppTextStyles.labelLarge,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        scan.vinNumber,
                                        style: AppTextStyles.bodySmall.copyWith(
                                            color: AppColors.mutedForeground),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Text(_formatDate(scan.createdAt),
                                  style: AppTextStyles.caption),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  'Status: ${scan.status}',
                                  style: AppTextStyles.labelMedium,
                                ),
                              ),
                              const SizedBox(width: 12),
                              InkWell(
                                onTap: openDetail,
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text('View Details',
                                      style: AppTextStyles.labelMedium),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date.millisecondsSinceEpoch == 0) return '—';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
