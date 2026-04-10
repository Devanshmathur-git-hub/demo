import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/app_card.dart';
import '../theme/app_colors.dart';
import '../models/consultation_item.dart';
import '../providers/app_state.dart';
import '../theme/app_text_styles.dart';
import '../widgets/main_bottom_nav.dart';

class ConsultationDetailScreen extends StatefulWidget {
  final VoidCallback onBack;
  final ConsultationItem consultation;

  const ConsultationDetailScreen({
    super.key,
    required this.onBack,
    required this.consultation,
  });

  @override
  State<ConsultationDetailScreen> createState() =>
      _ConsultationDetailScreenState();
}

class _ConsultationDetailScreenState extends State<ConsultationDetailScreen> {
  bool _isProcessing = false;
  String? _actionSuccess;
  bool _isLoading = false;
  String? _loadError;
  ConsultationItem? _latest;

  bool get isUpcoming => _c.status == 'upcoming';

  Color get _headerStartColor {
    switch ((_latest ?? widget.consultation).status) {
      case 'upcoming':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.surfaceLight;
    }
  }

  Color get _headerEndColor {
    switch ((_latest ?? widget.consultation).status) {
      case 'upcoming':
        return AppColors.primary.withOpacity(0.8);
      case 'completed':
        return const Color(0xFF059669);
      default:
        return AppColors.surfaceLight.withOpacity(0.8);
    }
  }

  Color get _headerTextColor {
    switch ((_latest ?? widget.consultation).status) {
      case 'cancelled':
        return AppColors.textPrimary;
      default:
        return Colors.white;
    }
  }

  ConsultationItem get _c => _latest ?? widget.consultation;

  Map<String, dynamic> get _raw => _c.raw;

  String _s(dynamic v) => (v ?? '').toString();

  Map<String, dynamic>? _m(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : null;

  bool _b(dynamic v) => v is bool ? v : (v?.toString().toLowerCase() == 'true');

  String? _firstNonEmpty(List<dynamic> values) {
    for (final v in values) {
      final s = _s(v).trim();
      if (s.isNotEmpty) return s;
    }
    return null;
  }

  String? get _expertName => _firstNonEmpty([
        _raw['expertName'],
        _raw['expert_name'],
        _m(_raw['expert'])?['name'],
        _c.expertName,
      ]);

  String? get _expertTitle => _firstNonEmpty([
        _raw['expertTitle'],
        _raw['expert_title'],
        _m(_raw['expert'])?['title'],
        _c.expertTitle,
      ]);

  String? get _vehicleName => _firstNonEmpty([
        _raw['vehicleName'],
        _raw['vehicle_name'],
        _m(_raw['vehicle'])?['name'],
        _c.vehicleName,
      ]);

  Map<String, dynamic>? get _vehicleMap =>
      _m(_raw['vehicle']) ??
      _m(_raw['vehicleInfo']) ??
      _m(_raw['vehicle_info']) ??
      _m(_raw['vinSpec']) ??
      _m(_m(_raw['result'])?['vinSpec']);

  String? get _vehicleMake => _firstNonEmpty([
        _raw['make'],
        _vehicleMap?['make'],
      ]);

  String? get _vehicleYear => _firstNonEmpty([
        _raw['year'],
        _vehicleMap?['year'],
      ]);

  String? get _vehicleModel => _firstNonEmpty([
        _raw['model'],
        _vehicleMap?['model'],
      ]);

  String? get _vehicleStyle => _firstNonEmpty([
        _raw['style'],
        _vehicleMap?['style'],
      ]);

  String? get _vin => _firstNonEmpty([
        _raw['vin'],
        _raw['vinNumber'],
        _raw['vin_number'],
        _m(_raw['vehicle'])?['vin'],
        _c.vin,
      ]);

  String? get _scheduledDate => _firstNonEmpty([
        _raw['date'],
        _raw['scheduledDate'],
        _raw['scheduled_date'],
        _c.date,
      ]);

  String? get _scheduledTime => _firstNonEmpty([
        _raw['time'],
        _raw['scheduledTime'],
        _raw['scheduled_time'],
        _c.time,
      ]);

  String? get _duration => _firstNonEmpty([
        _raw['duration'],
        _raw['callDuration'],
        _raw['call_duration'],
      ]);

  String? get _consultationType => _firstNonEmpty([
        _raw['type'],
        _raw['consultationType'],
        _raw['consultation_type'],
        _raw['mode'],
      ]);

  String? get _contactPhone => _firstNonEmpty([
        _m(_raw['contact'])?['phone'],
        _raw['phone'],
      ]);

  String? get _contactEmail => _firstNonEmpty([
        _m(_raw['contact'])?['email'],
        _raw['email'],
      ]);

  String? get _paymentText {
    final isPaid =
        _b(_raw['isPaid'] ?? _raw['paid'] ?? _raw['is_paid'] ?? _c.isPaid);
    final amount = _firstNonEmpty([
      _raw['amount'],
      _raw['price'],
      _raw['total'],
      _m(_raw['payment'])?['amount']
    ]);
    if (!isPaid && (amount == null || amount.isEmpty)) return null;
    if (amount != null && amount.trim().isNotEmpty)
      return isPaid
          ? 'Payment Confirmed - $amount'
          : 'Payment Pending - $amount';
    return isPaid ? 'Payment Confirmed' : 'Payment Pending';
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadLatest);
  }

  Future<void> _loadLatest() async {
    final id = widget.consultation.id;
    if (id.isEmpty) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    final appState = context.read<AppState>();
    final res = await appState.loadConsultationById(id);
    if (!mounted) return;

    if (res == null) {
      setState(() {
        _isLoading = false;
        _loadError = appState.consultationsError ??
            'Failed to load consultation details';
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _latest = res;
    });
  }

  String _shareLinkForConsultation() {
    // Best-effort: a stable deep link isn’t defined yet, so share a useful web URL.
    // If later you add an app deep link, we can swap this.
    final id = _c.id.trim();
    return id.isEmpty
        ? 'https://www.dealynapp.com/'
        : 'https://www.dealynapp.com/consultations/$id';
  }

  Future<void> _handleShare() async {
    final link = _shareLinkForConsultation();
    final title = (_vehicleName ?? '').trim().isNotEmpty
        ? 'Consultation: ${_vehicleName!.trim()}'
        : 'Consultation Details';
    final text = '$title\n$link';

    final box = context.findRenderObject() as RenderBox?;
    await Share.share(
      text,
      subject: title,
      sharePositionOrigin:
          box != null ? box.localToGlobal(Offset.zero) & box.size : null,
    );
  }

  Future<void> _copyShareLink() async {
    final link = _shareLinkForConsultation();
    await Clipboard.setData(ClipboardData(text: link));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link copied')),
    );
  }

  void _showShareSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Share', style: AppTextStyles.h4),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.ios_share, color: AppColors.accent),
                title: const Text('Share via…'),
                onTap: () {
                  Navigator.pop(context);
                  _handleShare();
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.copy, color: AppColors.primary),
                title: const Text('Copy link'),
                onTap: () {
                  Navigator.pop(context);
                  _copyShareLink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRescheduleDialog() {
    DateTime? selectedDate;
    String? selectedTime;
    final timeSlots = (() {
      final raw = _c.raw;
      final slots = raw['timeSlots'] ??
          raw['time_slots'] ??
          raw['availableTimes'] ??
          raw['available_times'];
      if (slots is List) {
        return slots
            .map((e) => e.toString())
            .where((s) => s.trim().isNotEmpty)
            .toList();
      }
      return <String>[];
    })();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Reschedule Consultation',
              style: TextStyle(color: AppColors.textPrimary)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose a new date and time for your consultation.',
                  style:
                      TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                const Text('Select New Date',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          selectedDate != null
                              ? '${selectedDate!.month}/${selectedDate!.day}/${selectedDate!.year}'
                              : 'Pick a date',
                          style: TextStyle(
                            color: selectedDate != null
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Select New Time',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                if (timeSlots.isEmpty)
                  const Text(
                    'No available time slots from server.',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: timeSlots.map((slot) {
                      final isSelected = selectedTime == slot;
                      return GestureDetector(
                        onTap: () => setDialogState(() => selectedTime = slot),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            slot,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedDate != null && selectedTime != null
                  ? () async {
                      Navigator.pop(context);
                      setState(() => _isProcessing = true);
                      final appState = context.read<AppState>();
                      final msg = await appState.rescheduleConsultation(
                        id: _c.id,
                        date: _formatDate(selectedDate!),
                        time: selectedTime!,
                      );

                      if (!mounted) return;
                      if (msg == null) {
                        setState(() {
                          _isProcessing = false;
                          _actionSuccess = null;
                          _loadError = appState.consultationsError ??
                              'Failed to reschedule consultation';
                        });
                        return;
                      }

                      setState(() {
                        _isProcessing = false;
                        _loadError = null;
                        _actionSuccess = msg;
                      });
                      Future.microtask(_loadLatest);
                    }
                  : null,
              child: const Text('Confirm Reschedule'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel Consultation',
            style: TextStyle(color: AppColors.textPrimary)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Are you sure you want to cancel this consultation? A full refund will be processed.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              const Text('Reason for cancellation (optional)',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Let us know why you\'re cancelling...',
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.warning.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: AppColors.warning),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Refunds are processed within 3-5 business days',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.warning),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep Consultation'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isProcessing = true);
              final appState = context.read<AppState>();
              final msg = await appState.cancelConsultation(
                id: _c.id,
                reason: reasonController.text,
              );

              if (!mounted) return;
              if (msg == null) {
                setState(() {
                  _isProcessing = false;
                  _actionSuccess = null;
                  _loadError = appState.consultationsError ??
                      'Failed to cancel consultation';
                });
                return;
              }

              setState(() {
                _isProcessing = false;
                _loadError = null;
                _actionSuccess = msg;
              });
              Future.microtask(_loadLatest);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Cancel Consultation'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    final messageController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Contact Support',
            style: TextStyle(color: AppColors.textPrimary)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Send us a message about this consultation and we\'ll get back to you.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              const Text('Your Message',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              TextField(
                controller: messageController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Describe your question or issue...',
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (messageController.text.trim().isEmpty) return;
              Navigator.pop(context);
              setState(() => _isProcessing = true);
              final appState = context.read<AppState>();
              final msg = await appState.createHelpEntry(
                subject: 'Consultation Support (${_c.id})',
                message: messageController.text.trim(),
              );

              if (!mounted) return;
              if (msg == null) {
                setState(() {
                  _isProcessing = false;
                  _actionSuccess = null;
                  _loadError =
                      appState.authError ?? 'Failed to send support message';
                });
                return;
              }

              setState(() {
                _isProcessing = false;
                _loadError = null;
                _actionSuccess = msg;
              });
            },
            child: const Text('Send Message'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicleTitle =
        [(_vehicleYear ?? '').trim(), (_vehicleMake ?? '').trim(), (_vehicleModel ?? '').trim(), (_vehicleStyle ?? '').trim()]
            .where((e) => e.isNotEmpty)
            .join(' ')
            .trim();
    final fallbackVehicleTitle = (_vehicleName ?? '').trim();
    final vehicleDisplayTitle = vehicleTitle.isNotEmpty
        ? vehicleTitle
        : (fallbackVehicleTitle.isNotEmpty ? fallbackVehicleTitle : 'Vehicle details unavailable');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 16,
                    right: 16,
                    bottom: 24,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_headerStartColor, _headerEndColor],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: widget.onBack,
                                icon:
                                    Icon(Icons.close, color: _headerTextColor),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Consultation Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _headerTextColor,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: _showShareSheet,
                            icon: Icon(Icons.share, color: _headerTextColor),
                            tooltip: 'Share',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 48),
                        child: Text(
                          isUpcoming
                              ? 'Your upcoming expert consultation'
                              : _c.status == 'completed'
                                  ? 'Consultation completed'
                                  : 'This consultation was cancelled',
                          style: TextStyle(
                            fontSize: 14,
                            color: _headerTextColor.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_loadError != null)
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          backgroundColor: AppColors.error.withOpacity(0.1),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: AppColors.error),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _loadError!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _loadLatest,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),

                      // Success Message
                      if (_actionSuccess != null)
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          backgroundColor: AppColors.success.withOpacity(0.1),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: AppColors.success),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _actionSuccess!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Expert Info
                      if ((_expertName ?? '').isNotEmpty ||
                          (_expertTitle ?? '').isNotEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Expert Assigned', style: AppTextStyles.h4),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: const Icon(Icons.person,
                                        color: AppColors.accent, size: 28),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(_expertName ?? '—',
                                            style: AppTextStyles.labelLarge),
                                        const SizedBox(height: 2),
                                        Text(
                                          _expertTitle ?? '',
                                          style: AppTextStyles.bodySmall
                                              .copyWith(
                                                  color: AppColors
                                                      .mutedForeground),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      if ((_scheduledDate ?? '').isNotEmpty ||
                          (_scheduledTime ?? '').isNotEmpty ||
                          (_duration ?? '').isNotEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Appointment Details',
                                  style: AppTextStyles.h4),
                              const SizedBox(height: 14),
                              if ((_scheduledDate ?? '').isNotEmpty)
                                _detailRow(Icons.calendar_today,
                                    'Scheduled Date', _scheduledDate!),
                              if ((_scheduledTime ?? '').isNotEmpty) ...[
                                const SizedBox(height: 10),
                                _detailRow(Icons.access_time, 'Scheduled Time',
                                    _scheduledTime!),
                              ],
                              if ((_duration ?? '').isNotEmpty) ...[
                                const SizedBox(height: 10),
                                _detailRow(
                                    Icons.timelapse, 'Duration', _duration!),
                              ],
                              if ((_consultationType ?? '').isNotEmpty) ...[
                                const SizedBox(height: 10),
                                _detailRow(Icons.phone_in_talk, 'Type',
                                    _consultationType!),
                              ],
                            ],
                          ),
                        ),

                      AppCard(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Vehicle Details', style: AppTextStyles.h4),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.directions_car,
                                      size: 20, color: AppColors.primary),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vehicleDisplayTitle,
                                          style: AppTextStyles.labelLarge,
                                        ),
                                        if (vehicleTitle.isNotEmpty &&
                                            fallbackVehicleTitle.isNotEmpty &&
                                            vehicleTitle !=
                                                fallbackVehicleTitle) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            fallbackVehicleTitle,
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                    color: AppColors
                                                        .mutedForeground),
                                          ),
                                        ],
                                        if ((_vin ?? '').isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text('VIN: ${_vin!}',
                                              style: AppTextStyles.caption),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if ((_contactPhone ?? '').isNotEmpty ||
                          (_contactEmail ?? '').isNotEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Contact Information',
                                  style: AppTextStyles.h4),
                              const SizedBox(height: 12),
                              if ((_contactPhone ?? '').isNotEmpty)
                                Row(
                                  children: [
                                    const Icon(Icons.phone,
                                        size: 16,
                                        color: AppColors.mutedForeground),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(_contactPhone!,
                                            style: AppTextStyles.bodySmall)),
                                  ],
                                ),
                              if ((_contactEmail ?? '').isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.email,
                                        size: 16,
                                        color: AppColors.mutedForeground),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(_contactEmail!,
                                            style: AppTextStyles.bodySmall)),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                      if ((_paymentText ?? '').isNotEmpty)
                        AppCard(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          backgroundColor: AppColors.surfaceLight,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _paymentText!
                                        .toLowerCase()
                                        .contains('confirmed')
                                    ? Icons.check_circle
                                    : Icons.info_outline,
                                size: 16,
                                color: _paymentText!
                                        .toLowerCase()
                                        .contains('confirmed')
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _paymentText!,
                                  style: AppTextStyles.labelMedium,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Action Buttons
                      if (isUpcoming && _actionSuccess == null) ...[
                        _buildActionButton(
                          label: 'Reschedule Consultation',
                          icon: Icons.refresh,
                          color: AppColors.primary,
                          onPressed: _showRescheduleDialog,
                        ),
                        const SizedBox(height: 12),
                        _buildActionButton(
                          label: 'Cancel Consultation',
                          icon: Icons.cancel_outlined,
                          color: AppColors.error,
                          onPressed: _showCancelDialog,
                        ),
                        const SizedBox(height: 12),
                        _buildActionButton(
                          label: 'Need Help?',
                          icon: Icons.help_outline,
                          color: AppColors.primary,
                          onPressed: _showHelpDialog,
                        ),
                      ] else
                        _buildActionButton(
                          label: 'Contact Support',
                          icon: Icons.help_outline,
                          color: AppColors.primary,
                          onPressed: _showHelpDialog,
                        ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Loading Overlay
          if (_isProcessing || _isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const MainBottomNav(currentIndex: 2),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: color),
        label: Text(label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withOpacity(0.5)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

Widget _detailRow(IconData icon, String title, String value) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppColors.primary),
      const SizedBox(width: 12),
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
