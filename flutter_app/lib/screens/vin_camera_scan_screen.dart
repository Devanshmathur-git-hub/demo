import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_field.dart';

class VinCameraScanScreen extends StatefulWidget {
  const VinCameraScanScreen({super.key});

  @override
  State<VinCameraScanScreen> createState() => _VinCameraScanScreenState();
}

class _VinCameraScanScreenState extends State<VinCameraScanScreen> {
  CameraController? _controller;
  bool _isInit = false;
  bool _isCapturing = false;
  bool _isRecognizing = false;
  String? _error;

  XFile? _captured;
  final _vinController = TextEditingController();
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    _vinController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        setState(() => _error = 'No camera available on this device.');
        return;
      }

      final back = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cams.first,
      );

      final c = CameraController(
        back,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await c.initialize();
      if (!mounted) return;

      setState(() {
        _controller = c;
        _isInit = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    setState(() {
      _isCapturing = true;
      _error = null;
    });

    try {
      final file = await c.takePicture();
      if (!mounted) return;
      setState(() {
        _captured = file;
        _isCapturing = false;
      });
      await _recognizeVinFromCaptured(file);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCapturing = false;
        _error = 'Failed to capture image. Please try again.';
      });
    }
  }

  Future<void> _recognizeVinFromCaptured(XFile file) async {
    setState(() {
      _isRecognizing = true;
      _error = null;
    });

    try {
      final input = InputImage.fromFilePath(file.path);
      final recognized = await _textRecognizer.processImage(input);
      final vin = _extractVin(recognized.text);

      if (!mounted) return;
      if (vin == null) {
        setState(() {
          _isRecognizing = false;
          _error =
              'Couldn’t detect a VIN in the photo. Retake or type it manually below.';
        });
        return;
      }

      setState(() {
        _isRecognizing = false;
        _vinController.text = vin;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isRecognizing = false;
        _error =
            'Couldn’t read text from the photo. Please retake or type the VIN manually.';
      });
    }
  }

  String? _extractVin(String rawText) {
    final upper = rawText.toUpperCase();
    // Remove spaces and common separators to support "VIN: 1HG CM8263 3A004352"
    final compact = upper.replaceAll(RegExp(r'[^A-Z0-9]'), '');
    // VIN does not contain I, O, Q.
    final re = RegExp(r'[A-HJ-NPR-Z0-9]{17}');
    final match = re.firstMatch(compact);
    return match?.group(0);
  }

  void _useVin() {
    final vin = _vinController.text.trim().toUpperCase();
    final normalized = vin.replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final valid = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(normalized);
    if (!valid) {
      setState(() => _error =
          'VIN must be 17 characters (letters/numbers; no I, O, or Q).');
      return;
    }
    Navigator.of(context).pop(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: _buildBody(),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null && !_isInit) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          ),
        ),
      );
    }

    if (!_isInit || _controller == null) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: CameraPreview(_controller!)),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  children: [
                    if (_captured == null)
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        backgroundColor: Colors.black.withOpacity(0.45),
                        child: Text(
                          'Point the camera at the VIN plate, then capture.',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (_error != null)
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        backgroundColor: AppColors.destructive.withOpacity(0.2),
                        child: Text(
                          _error!,
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.black,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: _captured == null ? _buildCaptureBar() : _buildVinEntryBar(),
        ),
      ],
    );
  }

  Widget _buildCaptureBar() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: _isCapturing
                ? 'Capturing...'
                : (_isRecognizing ? 'Reading VIN...' : 'Capture'),
            isFullWidth: true,
            onPressed: (_isCapturing || _isRecognizing) ? null : _capture,
          ),
        ),
      ],
    );
  }

  Widget _buildVinEntryBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Enter VIN',
            style: AppTextStyles.labelLarge.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        AppTextField(
          hintText: '17-character VIN',
          controller: _vinController,
          maxLength: 17,
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
        ),
        if (_isRecognizing) ...[
          const SizedBox(height: 8),
          Text(
            'Reading VIN from photo…',
            style: AppTextStyles.caption
                .copyWith(color: Colors.white.withOpacity(0.85)),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Retake',
                variant: ButtonVariant.outline,
                isFullWidth: true,
                onPressed: () => setState(() {
                  _captured = null;
                  _error = null;
                  _isRecognizing = false;
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: 'Use VIN',
                isFullWidth: true,
                isDisabled: _vinController.text.trim().length != 17,
                onPressed: _useVin,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
