import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'vin_scan_detail_screen.dart';

class HistoryDetailScreen extends StatelessWidget {
  final String scanId;

  const HistoryDetailScreen({super.key, required this.scanId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: VinScanDetailScreen(
        scanId: scanId,
        onBack: () => Navigator.of(context).pop(),
      ),
    );
  }
}
