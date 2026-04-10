import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../providers/app_state.dart';
import '../widgets/app_card.dart';
import '../widgets/app_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  String? _profileImagePath;
  final ImagePicker _picker = ImagePicker();
  bool _syncedFromProfile = false;

  // Profile data
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;

  String _formatCurrencyInt(int value) {
    final s = value.toString();
    return s.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  String _formatMonthYear(DateTime? dt) {
    if (dt == null) return '—';
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : '—';
    return '$m ${dt.year}';
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Future<void> _saveProfile() async {
    final appState = context.read<AppState>();
    final ok = await appState.updateMyProfile(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      location: _locationController.text.trim(),
    );

    if (!mounted) return;

    if (ok) {
      setState(() {
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appState.profileError ?? 'Failed to update profile'),
          backgroundColor: AppColors.destructive,
        ),
      );
    }
  }

  void _cancelEdit() {
    // Reset to original values
    final user = context.read<AppState>().user;
    _nameController.text = user?.name ?? 'Sarah Johnson';
    _emailController.text = user?.email ?? 'sarah.johnson@email.com';
    _phoneController.text = user?.phone ?? '+1 (555) 123-4567';
    _locationController.text = user?.location ?? 'Los Angeles, CA';

    setState(() {
      _isEditing = false;
    });
  }

  Future<void> _showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Profile Photo',
                style: AppTextStyles.h4.copyWith(color: AppColors.foreground),
              ),
              const SizedBox(height: 24),

              // Choose from Gallery
              _buildImageOption(
                icon: Icons.photo_library,
                label: 'Choose from Gallery',
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),

              const SizedBox(height: 12),

              // Take Photo
              _buildImageOption(
                icon: Icons.camera_alt,
                label: 'Take Photo',
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),

              if (_profileImagePath != null) ...[
                const SizedBox(height: 12),
                // Remove Photo
                _buildImageOption(
                  icon: Icons.delete,
                  label: 'Remove Photo',
                  isDestructive: true,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _profileImagePath = null;
                    });
                  },
                ),
              ],

              const SizedBox(height: 16),

              // Cancel
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? AppColors.destructive : AppColors.primary,
              size: 24,
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDestructive
                    ? AppColors.destructive
                    : AppColors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final appState = context.read<AppState>();
      final messenger = ScaffoldMessenger.of(context);

      // Ensure permissions (especially important on Android 13+ for gallery access).
      if (source == ImageSource.camera) {
        final cam = await Permission.camera.request();
        if (!cam.isGranted) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                  'Camera permission denied. Please enable it in Settings.'),
              backgroundColor: AppColors.destructive,
            ),
          );
          return;
        }
      } else {
        // Try both; permission_handler maps these appropriately per Android version.
        final photos = await Permission.photos.request();
        final storage = await Permission.storage.request();
        if (!(photos.isGranted || storage.isGranted)) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                  'Photos permission denied. Please enable it in Settings.'),
              backgroundColor: AppColors.destructive,
            ),
          );
          return;
        }
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _profileImagePath = image.path;
        });

        final url = await appState.uploadMyProfileImage(filePath: image.path);
        if (!mounted) return;
        if (url == null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(appState.profileError ??
                  appState.authError ??
                  'Failed to upload profile image'),
              backgroundColor: AppColors.destructive,
            ),
          );
          return;
        }

        // Switch from local preview to the server-hosted URL immediately.
        setState(() {
          _profileImagePath = null;
        });

        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: $e'),
          backgroundColor: AppColors.destructive,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.user;

    if (!_syncedFromProfile && user != null) {
      _syncedFromProfile = true;
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone;
      _locationController.text = user.location;
      // best-effort refresh from API
      Future.microtask(appState.loadMyProfile);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header with gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryHover],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  children: [
                    // Top row with back and edit buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => appState.goBack(),
                              icon: const Icon(Icons.arrow_back),
                              color: AppColors.primaryForeground,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profile',
                                  style: AppTextStyles.h3.copyWith(
                                    color: AppColors.primaryForeground,
                                  ),
                                ),
                                Text(
                                  'Manage your account information',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryForeground
                                        .withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: _isEditing ? _saveProfile : _toggleEdit,
                          icon: Icon(_isEditing ? Icons.save : Icons.edit),
                          color: AppColors.primaryForeground,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Avatar with camera button
                    Stack(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          backgroundImage: _profileImagePath != null
                              ? FileImage(File(_profileImagePath!))
                              : (user?.avatarUrl.isNotEmpty == true
                                  ? NetworkImage(user!.avatarUrl)
                                  : null) as ImageProvider<Object>?,
                          child: (_profileImagePath == null &&
                                  (user?.avatarUrl.isNotEmpty != true))
                              ? Text(
                                  _getInitials(_nameController.text),
                                  style: AppTextStyles.h2.copyWith(
                                    color: AppColors.primaryForeground,
                                  ),
                                )
                              : null,
                        ),

                        // Camera button overlay
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showImagePickerOptions,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _nameController.text,
                      style: AppTextStyles.h4.copyWith(
                        color: AppColors.primaryForeground,
                      ),
                    ),
                    Text(
                      (user?.status.isNotEmpty == true)
                          ? '${user!.status} • Member since ${_formatMonthYear(user.joinedAt)}'
                          : 'Member since ${_formatMonthYear(user?.joinedAt)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryForeground.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (appState.profileLoading) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Loading profile…',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ] else if (appState.profileError != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      appState.profileError!,
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.destructive),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Quick Stats
                  Row(
                    children: [
                      Expanded(
                        child: AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                '${user?.analysesDone ?? 0}',
                                style: AppTextStyles.h2.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Analyses Done',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                '\$${_formatCurrencyInt(user?.totalSaved ?? 0)}',
                                style: AppTextStyles.h2.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Total Saved',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Personal Information
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Personal Information', style: AppTextStyles.h4),
                      if (_isEditing)
                        IconButton(
                          onPressed: _cancelEdit,
                          icon: const Icon(Icons.close),
                          color: AppColors.mutedForeground,
                          iconSize: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildProfileField(
                          label: 'Full Name',
                          controller: _nameController,
                          isEditing: _isEditing,
                        ),
                        const SizedBox(height: 16),
                        _buildProfileField(
                          label: 'Email Address',
                          controller: _emailController,
                          isEditing: _isEditing,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        _buildProfileField(
                          label: 'Phone Number',
                          controller: _phoneController,
                          isEditing: _isEditing,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        _buildProfileField(
                          label: 'Location',
                          controller: _locationController,
                          isEditing: _isEditing,
                        ),
                        if (_isEditing) ...[
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Save Changes',
                                  onPressed: appState.profileLoading
                                      ? null
                                      : _saveProfile,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppButton(
                                  label: 'Cancel',
                                  variant: AppButtonVariant.outline,
                                  onPressed: _cancelEdit,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Account Preferences
                  Text('Account Preferences', style: AppTextStyles.h4),
                  const SizedBox(height: 12),

                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildPreferenceItem(
                          title: 'Change Password',
                          subtitle: 'Update your account password',
                          buttonLabel: 'Change',
                          onTap: () =>
                              appState.navigateTo(AppScreen.changePassword),
                        ),
                        const Divider(height: 24, color: AppColors.border),
                        _buildPreferenceItem(
                          title: 'Privacy Settings',
                          subtitle: 'Manage your privacy preferences',
                          buttonLabel: 'Manage',
                          onTap: () =>
                              appState.navigateTo(AppScreen.privacyPolicy),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Achievements
                  Text('Achievements', style: AppTextStyles.h4),
                  const SizedBox(height: 12),

                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildAchievement(
                          emoji: '🏆',
                          label: 'Smart Buyer',
                          color: AppColors.primary,
                        ),
                        _buildAchievement(
                          emoji: '💎',
                          label: 'Savings Expert',
                          color: AppColors.success,
                        ),
                        _buildAchievement(
                          emoji: '🎯',
                          label: 'Deal Hunter',
                          color: AppColors.accent,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100), // Bottom padding for nav bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}';
    } else if (parts.isNotEmpty) {
      return parts[0][0];
    }
    return 'U';
  }

  Widget _buildProfileField({
    required String label,
    required TextEditingController controller,
    required bool isEditing,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 4),
        if (isEditing)
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.foreground,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              filled: true,
              fillColor: AppColors.muted.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.primary),
              ),
            ),
          )
        else
          Text(
            controller.text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.foreground,
            ),
          ),
      ],
    );
  }

  Widget _buildPreferenceItem({
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: BorderSide(color: AppColors.border),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            buttonLabel,
            style: AppTextStyles.labelSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievement({
    required String emoji,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
