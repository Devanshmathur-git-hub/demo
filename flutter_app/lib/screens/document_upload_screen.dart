import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  String? _selectedFileName;
  double _selectedFileSize = 0;
  bool _isUploading = false;
  String? _error;

  void _handleFileSelect() {
    setState(() {
      _error = 'Document selection is not connected to a backend yet.';
    });
  }

  void _handleCameraCapture() {
    setState(() {
      _error = 'Camera capture is not connected to a backend yet.';
    });
  }

  void _handleUpload() {
    setState(() {
      _isUploading = false;
      _error =
          'Document analysis API is not available. Please try again later.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            _buildHeader(context, appState),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  if (_selectedFileName == null && !_isUploading) ...[
                    // File Upload Option
                    _buildUploadCard(),
                    const SizedBox(height: 16),

                    // Camera Option
                    _buildCameraCard(),
                  ],

                  // File Selected
                  if (_selectedFileName != null && !_isUploading)
                    _buildFileSelectedCard(),

                  // Upload Progress
                  if (_isUploading) _buildUploadingCard(),

                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: AppColors.destructive.withOpacity(0.08),
                      child: Text(
                        _error!,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.destructive),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Important Notes
                  _buildNotesCard(),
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
                icon: const Icon(Icons.arrow_back),
                color: AppColors.accentForeground,
              ),
              const SizedBox(width: 8),
              Text(
                'SmartSign Document Review',
                style: AppTextStyles.h4
                    .copyWith(color: AppColors.accentForeground),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Text(
              'Upload your purchase documents for AI-powered fee analysis',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.accentForeground.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard() {
    return GestureDetector(
      onTap: _handleFileSelect,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.upload_file,
                  size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text('Upload Document', style: AppTextStyles.h4),
            const SizedBox(height: 8),
            Text('PDF, JPG, or PNG files (max 5MB)',
                style: AppTextStyles.caption),
            const SizedBox(height: 16),
            AppButton(
              text: 'Choose File',
              variant: ButtonVariant.primary,
              size: ButtonSize.large,
              isFullWidth: true,
              onPressed: _handleFileSelect,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child:
                const Icon(Icons.camera_alt, size: 28, color: AppColors.accent),
          ),
          const SizedBox(height: 16),
          Text('Take Photo', style: AppTextStyles.h4),
          const SizedBox(height: 8),
          Text('Use your camera to capture the document',
              style: AppTextStyles.caption),
          const SizedBox(height: 16),
          AppButton(
            text: 'Open Camera',
            variant: ButtonVariant.outline,
            size: ButtonSize.large,
            isFullWidth: true,
            onPressed: _handleCameraCapture,
          ),
        ],
      ),
    );
  }

  Widget _buildFileSelectedCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.description,
                    size: 24, color: AppColors.success),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selectedFileName!, style: AppTextStyles.labelLarge),
                    Text('${_selectedFileSize.toStringAsFixed(2)} MB',
                        style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppButton(
            text: 'Analyze Document',
            variant: ButtonVariant.primary,
            size: ButtonSize.large,
            isFullWidth: true,
            onPressed: _handleUpload,
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Choose Different File',
            variant: ButtonVariant.outline,
            size: ButtonSize.large,
            isFullWidth: true,
            onPressed: () => setState(() => _selectedFileName = null),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadingCard() {
    return AppCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.upload, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text('Analyzing Document...', style: AppTextStyles.h4),
          const SizedBox(height: 16),
          Text('📄 Extracting text from document',
              style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text('🤖 AI analyzing fees and terms', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Text('💡 Generating smart tips', style: AppTextStyles.caption),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.muted,
              color: AppColors.primary,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return AppCard(
      backgroundColor: AppColors.muted.withOpacity(0.2),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Important Notes', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                Text('• Ensure document text is clear and readable',
                    style: AppTextStyles.caption),
                Text('• All fee information should be visible',
                    style: AppTextStyles.caption),
                Text('• Your documents are processed securely and not stored',
                    style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
