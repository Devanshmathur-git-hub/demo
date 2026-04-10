import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_card.dart';
import 'vin_scan_images_screen.dart';

class VinScanDetailScreen extends StatelessWidget {
  final String scanId;
  final VoidCallback onBack;

  const VinScanDetailScreen({
    super.key,
    required this.scanId,
    required this.onBack,
  });

  String _safeFilePart(String s) {
    final trimmed = s.trim();
    if (trimmed.isEmpty) return 'NA';
    return trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]+'), '_');
  }

  Future<Directory> _bestExportDir() async {
    if (Platform.isAndroid) {
      final downloads = Directory('/storage/emulated/0/Download');
      if (await downloads.exists()) return downloads;
      final ext = await getExternalStorageDirectory();
      if (ext != null) return ext;
    }
    return getApplicationDocumentsDirectory();
  }

  Future<bool> _ensureWritePermission() async {
    if (!Platform.isAndroid) return true;
    // On modern Android this may be ignored/auto-granted, but it's safe.
    final storage = await Permission.storage.request();
    final photos = await Permission.photos.request();
    return storage.isGranted || photos.isGranted;
  }

  String _formatDateShort(DateTime dt) {
    if (dt.millisecondsSinceEpoch == 0) return '—';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(num v) {
    final s = v.toStringAsFixed(0);
    final withCommas = s.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '\$$withCommas';
  }

  Map<String, dynamic> _decodeResponseJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <String, dynamic>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return const <String, dynamic>{};
  }

  Map<String, dynamic>? _map(dynamic v) =>
      (v is Map) ? Map<String, dynamic>.from(v) : null;

  double _double(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0.0;
  }

  double _moneyToDouble(dynamic v) {
    if (v is num) return v.toDouble();
    final s = (v ?? '').toString();
    final cleaned = s.replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  int _int(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  String _str(dynamic v) => (v == null) ? '' : v.toString();

  List<String> _extractImageUrls(dynamic jsonLike) {
    final out = <String>{};
    final urlRe = RegExp(r'https?:\/\/\S+');
    bool looksLikeImageUrl(String s) {
      final lower = s.toLowerCase();
      if (!lower.startsWith('http')) return false;
      if (lower.contains('cloudinary') ||
          lower.contains('/uploads/') ||
          lower.contains('storage')) return true;
      return lower.endsWith('.jpg') ||
          lower.endsWith('.jpeg') ||
          lower.endsWith('.png') ||
          lower.endsWith('.webp') ||
          lower.endsWith('.gif');
    }

    void walk(dynamic v) {
      if (v == null) return;
      if (v is String) {
        for (final m in urlRe.allMatches(v)) {
          final url = m.group(0);
          if (url != null && looksLikeImageUrl(url)) out.add(url);
        }
        if (looksLikeImageUrl(v)) out.add(v);
        return;
      }
      if (v is List) {
        for (final e in v) {
          walk(e);
        }
        return;
      }
      if (v is Map) {
        for (final entry in v.entries) {
          // common keys
          final k = entry.key.toString().toLowerCase();
          if (k.contains('image') ||
              k.contains('photo') ||
              k.contains('screenshot') ||
              k.contains('attachment')) {
            walk(entry.value);
          } else {
            walk(entry.value);
          }
        }
      }
    }

    walk(jsonLike);
    return out.toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FutureBuilder(
          future: appState.loadVinScanById(scanId),
          builder: (context, snapshot) {
            final scan = snapshot.data;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (scan == null) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back,
                              color: AppColors.foreground),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text('VIN Scan Details',
                                style: AppTextStyles.h4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: AppCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Unable to load scan details.',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.destructive),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () =>
                                (context as Element).markNeedsBuild(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            final created = _formatDateShort(scan.createdAt);
            final payload = _decodeResponseJson(scan.responseJson);
            final result = _map(payload['result']);
            final vinSpec =
                _map(payload['vinSpec']) ??
                _map(payload['vin_spec']) ??
                _map(result?['vinSpec']) ??
                _map(result?['vin_spec']);
            final vehicle =
                _map(payload['vehicle']) ??
                    _map(payload['data']?['vehicle']) ??
                    vinSpec;
            final imageUrls = _extractImageUrls(payload);

            final year = _str(vinSpec?['year'] ?? vehicle?['year']);
            final make = _str(vinSpec?['make'] ?? vehicle?['make']);
            final model = _str(vinSpec?['model'] ?? vehicle?['model']);
            final trim = _str(vinSpec?['trim'] ?? vehicle?['trim']);
            final vehicleName =
                [year, make, model].where((e) => e.trim().isNotEmpty).join(' ');

            final dealerPrice = _double(payload['dealerPrice'] ??
                payload['dealer_price'] ??
                payload['price']);
            final marketPrice = _double(payload['marketPrice'] ??
                payload['market_price'] ??
                payload['market_average']);

            final msrpRaw = vinSpec?['msrp'];
            final invoiceRaw = vinSpec?['invoice'];
            final msrp = _moneyToDouble(msrpRaw);
            final invoice = _moneyToDouble(invoiceRaw);
            final hasRange = msrp > 0 && invoice > 0;
            final savings = hasRange ? (msrp - invoice) : 0.0;

            final smartTip = _str(payload['smartTip'] ?? payload['smart_tip']);

            Future<void> handleShare() async {
              final title = vehicleName.trim().isNotEmpty
                  ? 'VIN Scan: ${vehicleName.trim()}'
                  : 'VIN Scan Details';
              final body = [
                title,
                'VIN: ${scan.vinNumber}',
                'Scan ID: ${scan.id}',
                if (created.trim().isNotEmpty && created != '—')
                  'Date: $created',
              ].join('\n');

              final box = context.findRenderObject() as RenderBox?;
              await Share.share(
                body,
                subject: title,
                sharePositionOrigin:
                    box != null ? box.localToGlobal(Offset.zero) & box.size : null,
              );
            }

            Future<void> handleDownload() async {
              try {
                final ok = await _ensureWritePermission();
                if (!ok) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Storage permission denied')),
                  );
                  return;
                }

                final dir = await _bestExportDir();
                final vinPart = _safeFilePart(scan.vinNumber);
                final datePart =
                    created.trim().isNotEmpty && created != '—' ? _safeFilePart(created) : 'date';
                final file = File(
                    '${dir.path}/vin_scan_${vinPart}_$datePart.json');

                final exportPayload = <String, dynamic>{
                  'id': scan.id,
                  'vinNumber': scan.vinNumber,
                  'status': scan.status,
                  'createdAt': scan.createdAt.toIso8601String(),
                  'updatedAt': scan.updatedAt.toIso8601String(),
                  'response': payload,
                };

                const encoder = JsonEncoder.withIndent('  ');
                await file.writeAsString(encoder.convert(exportPayload));

                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Saved: ${file.path}')),
                );

                // Optional: open share sheet immediately so user can export it out.
                final xfile = XFile(file.path, mimeType: 'application/json');
                await Share.shareXFiles(
                  [xfile],
                  subject: 'VIN Scan Report',
                  text: 'VIN scan report for ${scan.vinNumber}',
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Download failed: ${e.toString().replaceAll('Exception: ', '')}',
                    ),
                  ),
                );
              }
            }

            return Column(
              children: [
                // Header row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back,
                            color: AppColors.foreground),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text('VIN Scan Details',
                              style: AppTextStyles.h4)),
                      IconButton(
                        onPressed: handleShare,
                        icon: const Icon(Icons.share,
                            color: AppColors.mutedForeground),
                        tooltip: 'Share',
                      ),
                      IconButton(
                        onPressed: handleDownload,
                        icon: const Icon(Icons.download,
                            color: AppColors.mutedForeground),
                        tooltip: 'Download',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Purple banner card (like screenshot)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryHover],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VIN Scan Details',
                            style: AppTextStyles.labelLarge
                                .copyWith(color: AppColors.primaryForeground)),
                        const SizedBox(height: 6),
                        Text('ID: ${scan.id}',
                            style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryForeground
                                    .withOpacity(0.85))),
                        const SizedBox(height: 8),
                        Text(scan.vinNumber,
                            style: AppTextStyles.h4
                                .copyWith(color: AppColors.primaryForeground)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(created,
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryForeground
                                        .withOpacity(0.85))),
                            const SizedBox(width: 10),
                            Text('•',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryForeground
                                        .withOpacity(0.85))),
                            const SizedBox(width: 10),
                            Text(
                              scan.status.isNotEmpty ? scan.status : '—',
                              style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryForeground
                                      .withOpacity(0.85)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    children: [
                      if (imageUrls.isNotEmpty) ...[
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Icon(Icons.photo_library,
                                    size: 16, color: AppColors.accent),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Images',
                                        style: AppTextStyles.labelLarge),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${imageUrls.length} attachment(s) found',
                                      style: AppTextStyles.caption.copyWith(
                                          color: AppColors.mutedForeground),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => VinScanImagesScreen(
                                          imageUrls: imageUrls),
                                    ),
                                  );
                                },
                                child: const Text('View Images'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Vehicle Information
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(Icons.directions_car,
                                      size: 16, color: AppColors.success),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text('Vehicle Information',
                                      style: AppTextStyles.labelLarge),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    if (imageUrls.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('No images available'),
                                        ),
                                      );
                                      return;
                                    }
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => VinScanImagesScreen(
                                          imageUrls: imageUrls,
                                        ),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: imageUrls.isNotEmpty
                                        ? AppColors.accent
                                        : AppColors.mutedForeground,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    visualDensity: VisualDensity.compact,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(Icons.photo_library, size: 18),
                                  label: const Text('View Images'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              vehicleName.isNotEmpty
                                  ? vehicleName
                                  : 'Vehicle details unavailable',
                              style: AppTextStyles.h4,
                            ),
                            if (trim.trim().isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(trim, style: AppTextStyles.caption),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                    child: _kv(
                                        'Make', make.isNotEmpty ? make : '—')),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: _kv('Model',
                                        model.isNotEmpty ? model : '—')),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                    child: _kv(
                                        'Year', year.isNotEmpty ? year : '—')),
                                const SizedBox(width: 12),
                                Expanded(child: _kv('VIN', scan.vinNumber)),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Pricing Analysis
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.success.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(Icons.attach_money,
                                      size: 16, color: AppColors.success),
                                ),
                                const SizedBox(width: 10),
                                Text('Pricing Analysis',
                                    style: AppTextStyles.labelLarge),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _pricingRow(
                                'Dealer Price',
                                dealerPrice > 0
                                    ? _formatCurrency(dealerPrice)
                                    : '—'),
                            const SizedBox(height: 8),
                            _pricingRow(
                                'Market Range',
                                hasRange
                                    ? '${msrpRaw ?? _formatCurrency(msrp)} - ${invoiceRaw ?? _formatCurrency(invoice)}'
                                    : (marketPrice > 0
                                        ? _formatCurrency(marketPrice)
                                        : '—')),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.muted.withOpacity(0.12),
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
                                    savings != 0 ? _formatCurrency(savings.abs()) : '—',
                                    style: AppTextStyles.labelLarge.copyWith(
                                      color: savings >= 0
                                          ? AppColors.success
                                          : AppColors.destructive,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Vehicle History (best-effort / placeholders)
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(Icons.history,
                                      size: 16, color: AppColors.primary),
                                ),
                                const SizedBox(width: 10),
                                Text('Vehicle History',
                                    style: AppTextStyles.labelLarge),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _chip(
                                    'Ownership',
                                    payload.containsKey('owners')
                                        ? '${_int(payload['owners'])} Previous'
                                        : '—'),
                                _chip(
                                    'Accidents',
                                    payload.containsKey('accidents')
                                        ? _str(payload['accidents'])
                                        : '—'),
                                _chip(
                                    'Title',
                                    payload.containsKey('title')
                                        ? _str(payload['title'])
                                        : '—'),
                                _chip(
                                    'Records',
                                    payload.containsKey('records')
                                        ? '${_int(payload['records'])} records'
                                        : '—'),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Smart tips
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(Icons.lightbulb,
                                      size: 16, color: AppColors.accent),
                                ),
                                const SizedBox(width: 10),
                                Text('Smart Tips',
                                    style: AppTextStyles.labelLarge),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              smartTip.trim().isNotEmpty
                                  ? smartTip
                                  : 'No tips available for this scan yet.',
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.mutedForeground),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Bottom CTAs (like screenshot)
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => appState.upgradeToPremium(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.primaryForeground,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Get Full Premium Report'),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () =>
                                  appState.startConsultationBooking(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.foreground,
                                side: BorderSide(color: AppColors.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Text('Book Expert Consultation'),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // (Removed "All Details" section per QA request)
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.mutedForeground)),
        const SizedBox(height: 2),
        Text(v, style: AppTextStyles.labelMedium),
      ],
    );
  }

  Widget _pricingRow(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k,
            style: AppTextStyles.caption
                .copyWith(color: AppColors.mutedForeground)),
        Text(v, style: AppTextStyles.labelMedium),
      ],
    );
  }

  Widget _chip(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.muted.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: AppTextStyles.caption
                  .copyWith(color: AppColors.mutedForeground)),
          const SizedBox(height: 2),
          Text(value, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }

  // Intentionally removed raw JSON display; UI shows structured fields only.
}

// moved JsonViewer to widgets/json_viewer.dart
