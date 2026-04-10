import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/app_card.dart';
import '../theme/app_colors.dart';
import '../providers/app_state.dart';
import '../models/consultation_item.dart';

class ConsultationsScreen extends StatefulWidget {
  final Function(ConsultationItem) onViewDetail;
  final VoidCallback onBookNew;

  const ConsultationsScreen({
    super.key,
    required this.onViewDetail,
    required this.onBookNew,
  });

  @override
  State<ConsultationsScreen> createState() => _ConsultationsScreenState();
}

class _ConsultationsScreenState extends State<ConsultationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().loadConsultations();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<ConsultationItem> _upcoming(AppState s) => s.upcomingConsultations;
  List<ConsultationItem> _past(AppState s) => s.pastConsultations;

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String text;

    final s = status.trim().toLowerCase();
    switch (s) {
      case 'active':
        bgColor = AppColors.destructive.withOpacity(0.18);
        textColor = AppColors.destructive;
        text = 'Active';
        break;
      case 'upcoming':
        bgColor = AppColors.primary;
        textColor = Colors.white;
        text = 'Upcoming';
        break;
      case 'completed':
        bgColor = AppColors.success;
        textColor = Colors.white;
        text = 'Completed';
        break;
      case 'cancelled':
      case 'canceled':
        bgColor = AppColors.surfaceLight;
        textColor = AppColors.textSecondary;
        text = 'Cancelled';
        break;
      default:
        bgColor = AppColors.surfaceLight;
        textColor = AppColors.textSecondary;
        text = status.trim().isEmpty ? '—' : status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildConsultationCard(ConsultationItem consultation) {
    return GestureDetector(
      onTap: () => widget.onViewDetail(consultation),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.person,
                      color: AppColors.accent, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consultation.expertName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        consultation.expertTitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(consultation.status),
              ],
            ),
            const SizedBox(height: 16),
            // Date & Time
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  consultation.date,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Text(
                  consultation.time,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary),
                ),
              ],
            ),
            // (Removed VIN box per UI request)
            // View Details
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'View Details',
                  style: TextStyle(
                      fontSize: 13,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(Icons.calendar_today,
                  size: 32, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              type == 'upcoming'
                  ? 'No Upcoming Consultations'
                  : 'No Past Consultations',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              type == 'upcoming'
                  ? 'Book a consultation to get expert advice on your vehicle purchase'
                  : 'Your completed consultations will appear here',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            if (type == 'upcoming') ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: widget.onBookNew,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: const Text('Book a Consultation'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final upcomingConsultations = _upcoming(appState);
    final pastConsultations = _past(appState);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 28,
              left: 24,
              right: 24,
              bottom: 22,
            ),
            decoration: const BoxDecoration(
              gradient: AppColors.gradientAccent,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Consultations',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentForeground,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Manage your expert consultations',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.accentForeground.withOpacity(0.75),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Tab Bar
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              indicatorPadding: const EdgeInsets.all(4),
              labelColor: AppColors.foreground,
              unselectedLabelColor: AppColors.mutedForeground,
              labelStyle:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              unselectedLabelStyle:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: 'Upcoming (${upcomingConsultations.length})'),
                Tab(text: 'Past (${pastConsultations.length})'),
              ],
            ),
          ),
          // Tab Content
          Expanded(
            child: Builder(
              builder: (context) {
                if (appState.consultationsLoading) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.accent));
                }
                if (appState.consultationsError != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            appState.consultationsError!,
                            textAlign: TextAlign.center,
                            style:
                                const TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () =>
                                context.read<AppState>().loadConsultations(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.accent),
                              foregroundColor: AppColors.accent,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Upcoming
                    upcomingConsultations.isNotEmpty
                        ? ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: upcomingConsultations.length + 1,
                            itemBuilder: (context, index) {
                              if (index == upcomingConsultations.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      top: 8, bottom: 100),
                                  child: OutlinedButton(
                                    onPressed: widget.onBookNew,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: AppColors.accent),
                                      foregroundColor: AppColors.accent,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                    ),
                                    child:
                                        const Text('Book Another Consultation'),
                                  ),
                                );
                              }
                              return _buildConsultationCard(
                                  upcomingConsultations[index]);
                            },
                          )
                        : _buildEmptyState('upcoming'),
                    // Past
                    pastConsultations.isNotEmpty
                        ? ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                            itemCount: pastConsultations.length,
                            itemBuilder: (context, index) {
                              return _buildConsultationCard(
                                  pastConsultations[index]);
                            },
                          )
                        : _buildEmptyState('past'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
