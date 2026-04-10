import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';
import '../widgets/gradient_header.dart';
import 'vin_camera_scan_screen.dart';

class VinScanScreen extends StatefulWidget {
  const VinScanScreen({super.key});

  @override
  State<VinScanScreen> createState() => _VinScanScreenState();
}

class _VinScanScreenState extends State<VinScanScreen> {
  final _vinController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isScanning = false;
  bool _submitting = false;
  String? _error;

  static final _vinRegex = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$');

  @override
  void initState() {
    super.initState();
    _vinController.addListener(_onFormChanged);
    _priceController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _vinController.removeListener(_onFormChanged);
    _priceController.removeListener(_onFormChanged);
    _vinController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleCameraScan() async {
    setState(() {
      _isScanning = true;
      _error = null;
    });

    final vin = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const VinCameraScanScreen()),
    );

    if (!mounted) return;
    setState(() {
      _isScanning = false;
      if (vin != null && vin.isNotEmpty) {
        final normalized =
            vin.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
        _vinController.text = normalized;
      }
    });
  }

  Future<void> _handleManualSubmit() async {
    final appState = context.read<AppState>();
    final vin = _vinController.text
        .trim()
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final priceRaw = _priceController.text.trim().replaceAll(',', '');
    final price = double.tryParse(priceRaw);

    if (!_vinRegex.hasMatch(vin)) {
      setState(() => _error =
          'VIN must be 17 characters (letters/numbers; no I, O, or Q).');
      return;
    }
    if (price == null || price <= 0) {
      setState(
          () => _error = 'Please enter a valid dealer price (greater than 0).');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final ok = await appState.createVinScan(
      vinNumber: vin,
      dealerPrice: price,
    );

    if (!mounted) return;
    if (!ok) {
      setState(() {
        _submitting = false;
        _error =
            appState.vinScanCreateError ?? 'VIN scan failed. Please try again.';
      });
    } else {
      setState(() {
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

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
                        'SmartBuy VIN Scanner',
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
                      'Get instant market price insights for any vehicle',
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
                  // Camera Scan Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            size: 28,
                            color: AppColors.accentForeground,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Scan VIN with Camera',
                          style: AppTextStyles.h4.copyWith(
                            color: AppColors.accentForeground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Point your camera at the VIN for instant scanning',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.accentForeground.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isScanning ? null : _handleCameraScan,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.accent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isScanning
                                ? Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text('Scanning...'),
                                    ],
                                  )
                                : const Text('Start Camera Scan'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Divider
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('OR', style: AppTextStyles.caption),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Manual Entry Card
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Manual VIN Entry', style: AppTextStyles.h4),
                        const SizedBox(height: 24),
                        AppTextField(
                          label: 'Vehicle VIN (17 characters)',
                          hintText: 'Enter 17-character VIN',
                          controller: _vinController,
                          maxLength: 17,
                          textCapitalization: TextCapitalization.characters,
                          style: AppTextStyles.mono,
                          onChanged: (_) => setState(() {}),
                        ),
                        Text(
                          '${_vinController.text.length}/17 characters',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: "Dealer's Asking Price (\$)",
                          hintText: 'Enter dealer price',
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 24),
                        if (_error != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.destructive.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                      AppColors.destructive.withOpacity(0.3)),
                            ),
                            child: Text(
                              _error!,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.destructive),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        AppButton(
                          text: _submitting
                              ? 'Checking...'
                              : 'Get Price Analysis',
                          variant: ButtonVariant.primary,
                          size: ButtonSize.large,
                          isFullWidth: true,
                          isDisabled: _vinController.text.length != 17 ||
                              _priceController.text.isEmpty ||
                              _submitting,
                          onPressed: _handleManualSubmit,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // (Removed static tip content — keep UI API-driven)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
