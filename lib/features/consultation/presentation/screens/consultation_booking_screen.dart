import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/color_constants.dart';
import '../../../../core/models/models.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../shared/widgets/animated_gradient_backdrop.dart';
import '../../../../shared/widgets/auto_hide_glass_scaffold.dart';
import '../../../../shared/widgets/glass_app_bar.dart';
import '../../../../shared/widgets/glass_button.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/glass_chip.dart';
import '../../../../shared/widgets/glass_toast.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../../shared/widgets/system_states.dart';
import '../providers/consultation_provider.dart';
import '../widgets/booking_confirmation_modal.dart';
import '../widgets/counselor_info_card.dart';
import '../widgets/rolling_calendar_strip.dart';
import '../widgets/slot_grid.dart';

class ConsultationBookingScreen extends ConsumerStatefulWidget {
  const ConsultationBookingScreen({super.key});

  @override
  ConsumerState<ConsultationBookingScreen> createState() =>
      _ConsultationBookingScreenState();
}

class _ConsultationBookingScreenState
    extends ConsumerState<ConsultationBookingScreen> {
  final _customTopicController = TextEditingController();

  final List<String> _commonTopics = const [
    'University Shortlisting & SOP Review',
    'Visa Mock Interview Prep',
    'Financial Solvency & Sponsor Audit',
    'Post-Admit & Housing Guidance',
  ];

  @override
  void dispose() {
    _customTopicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final consultationState = ref.watch(consultationProvider);

    ref.listen(consultationProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        GlassToast.show(context,
            message: next.errorMessage!, type: GlassToastType.error);
      }
    });

    return AnimatedGradientBackdrop(
      child: AutoHideGlassScaffold(
        appBar: GlassAppBar(
          showBackButton: true,
          showBrandLogo: false,
          showNotificationButton: false,
          showProfileAvatar: true,
          title: 'Consultation',
          subtitle: '1-on-1 Video Session',
          trailingActions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, size: 20),
              tooltip: 'Refresh Slots',
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              onPressed: () {
                ref.read(consultationProvider.notifier).loadInitialData();
              },
            ),
          ],
        ),
        body: consultationState.isLoading &&
                consultationState.availableSlots.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  GlassSkeletonCard(height: 120),
                  SizedBox(height: 14),
                  GlassSkeletonCard(height: 160),
                ],
              )
            : consultationState.errorMessage != null &&
                    consultationState.availableSlots.isEmpty
                ? GlassErrorState(
                    title: 'Unable to Load Schedule',
                    message: consultationState.errorMessage!,
                    onRetry: () => ref
                        .read(consultationProvider.notifier)
                        .loadInitialData(),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                    children: [
                      // Editorial Hero Header (Stitch consultation/source.html)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.trustTealBright
                                        : AppColors.trustTeal,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'ADVISOR SESSION',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      letterSpacing: 1.1,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Book Consultation',
                              style: AppTextStyles.displaySmall.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 1. Counselor Profile Card
                      const CounselorInfoCard(),
                      const SizedBox(height: 18),

                      // 2. 7-Day Rolling Calendar Strip
                      RollingCalendarStrip(
                        selectedDate: consultationState.selectedDate,
                        onSelectDate: (date) {
                          ref
                              .read(consultationProvider.notifier)
                              .selectDate(date);
                        },
                      ),
                      const SizedBox(height: 20),

                      // 3. Time Slots Grid
                      SlotGrid(
                        slots: consultationState.availableSlots,
                        selectedSlotTime: consultationState.selectedSlotTime,
                        onSelectSlot: (slotTime) {
                          ref
                              .read(consultationProvider.notifier)
                              .selectSlot(slotTime);
                        },
                      ),
                      const SizedBox(height: 20),

                      // 4. Consultation Topic Glass Chips
                      Text(
                        'Consultation Topic',
                        style: AppTextStyles.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _commonTopics.map((topic) {
                          final isSelected =
                              consultationState.selectedTopic == topic;
                          return GlassChip(
                            label: topic,
                            isSelected: isSelected,
                            icon: isSelected ? Icons.check_rounded : null,
                            selectedColor: isDark
                                ? AppColors.sapphireBright
                                : AppColors.sapphireBlue,
                            onTap: () {
                              ref
                                  .read(consultationProvider.notifier)
                                  .setTopic(topic);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // 5. Confirm Appointment Pill CTA Button
                      GlassButton(
                        label: consultationState.isBooking
                            ? 'Reserving Slot...'
                            : consultationState.selectedSlotTime != null
                                ? 'Confirm ${consultationState.selectedSlotTime} Booking'
                                : 'Select a Slot to Continue',
                        trailingIcon: Icons.arrow_forward_rounded,
                        isLoading: consultationState.isBooking,
                        minHeight: 50,
                        onPressed: consultationState.canBook
                            ? () => _handleBookAppointment(context)
                            : null,
                      ),
                      const SizedBox(height: 28),

                      // 6. Upcoming / Recent Bookings Ledger
                      if (consultationState.bookedConsultations.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Your Scheduled Consultations',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${consultationState.bookedConsultations.length} Active',
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.trustTealBright
                                    : AppColors.sapphireBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...consultationState.bookedConsultations.map((booking) =>
                            _buildBookingHistoryCard(context, booking, isDark)),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
      ),
    );
  }

  Widget _buildBookingHistoryCard(
      BuildContext context, ConsultationBooking booking, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        enableBlur: false,
        borderRadius: DesignTokens.radiusCard,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.trustTeal.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.video_camera_front_outlined,
                color: isDark ? AppColors.trustTealBright : AppColors.trustTeal,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.topic,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatDate(booking.date)} • ${booking.slotTime} (${booking.counselorName})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const StatusBadge(
              status: 'verified',
              customLabel: 'CONFIRMED',
              size: StatusBadgeSize.small,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBookAppointment(BuildContext context) async {
    final booking =
        await ref.read(consultationProvider.notifier).bookAppointment();
    if (booking != null && context.mounted) {
      BookingConfirmationModal.show(
        context,
        booking: booking,
        onDismiss: () {
          ref.read(consultationProvider.notifier).clearLastBooking();
        },
      );
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}
