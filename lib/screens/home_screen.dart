import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/calendar_grid.dart';
import '../utils/mm_calendar_utils.dart';
import 'day_detail_screen.dart';
import 'calendar_design_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _goToPreviousMonth() {
    ref.read(selectedDateProvider.notifier).update((state) {
      final newDate = DateTime(state.year, state.month - 1, 1);
      _fadeController.reset();
      _fadeController.forward();
      return newDate;
    });
  }

  void _goToNextMonth() {
    ref.read(selectedDateProvider.notifier).update((state) {
      final newDate = DateTime(state.year, state.month + 1, 1);
      _fadeController.reset();
      _fadeController.forward();
      return newDate;
    });
  }

  void _goToToday() {
    ref.read(selectedDateProvider.notifier).state = DateTime.now();
    _fadeController.reset();
    _fadeController.forward();
  }

  void _openDayDetail(DateTime date) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            DayDetailScreen(date: date),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _openCalendarDesign(DateTime currentMonth) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CalendarDesignScreen(currentMonth: currentMonth),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final currentMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final monthName = DateFormat('MMMM yyyy').format(currentMonth);
    final mmYear = MmCalendarUtils.getMyanmarYear(currentMonth);
    final backgroundImage = ref.watch(backgroundImageProvider);

    return Container(
      decoration: backgroundImage != null
          ? BoxDecoration(
              image: DecorationImage(
                image: FileImage(backgroundImage),
                fit: BoxFit.cover,
              ),
            )
          : const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.bgLight, Color(0xFFDADFEA)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Header with gradient
              _buildHeader(monthName, mmYear),
              // Scrollable content
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        // Calendar card
                        _buildCalendarCard(currentMonth),
                        // Selected day preview
                        _buildSelectedDayPreview(selectedDate),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: _buildFABs(currentMonth, selectedDate),
      ),
    );
  }

  Widget _buildHeader(String monthName, int mmYear) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.headerGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.toneCharcoal.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // App title
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🗓️', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                'MM Calendar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary.withValues(alpha: 0.95),
                ),
              ),
              const SizedBox(width: 8),
              const Text('✨', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 12),
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navButton(Icons.chevron_left_rounded, _goToPreviousMonth),
              GestureDetector(
                onTap: _goToToday,
                child: Column(
                  children: [
                    Text(
                      monthName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Myanmar Year $mmYear',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              _navButton(Icons.chevron_right_rounded, _goToNextMonth),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 28),
      ),
    );
  }

  Widget _buildCalendarCard(DateTime currentMonth) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.toneCream,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.toneCharcoal.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CalendarGrid(currentMonth: currentMonth),
    );
  }

  Widget _buildSelectedDayPreview(DateTime selectedDate) {
    final info = MmCalendarUtils.getFullDateInfo(selectedDate);
    final dayName = DateFormat('EEEE').format(selectedDate);
    final dateStr = DateFormat('d MMMM yyyy').format(selectedDate);
    final holidays = info['holidays'] as List<String>;

    return GestureDetector(
      onTap: () => _openDayDetail(selectedDate),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.toneCream, AppColors.surfaceSky],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.toneCharcoal.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Moon phase circle
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: AppColors.headerGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  info['moonPhaseEmoji'] as String,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Date info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$dayName • $dateStr',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    info['mmDateString'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (holidays.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '🎉 ${holidays.join(', ')}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.holidayColor,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textLight,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFABs(DateTime currentMonth, DateTime selectedDate) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Image picker FAB
        FloatingActionButton.small(
          heroTag: 'image',
          onPressed: () =>
              ref.read(backgroundImageProvider.notifier).pickImage(),
          backgroundColor: AppColors.primaryPink,
          foregroundColor: AppColors.toneCharcoal,
          child: const Icon(Icons.image_rounded, size: 20),
        ),
        const SizedBox(height: 10),
        // Calendar design FAB
        FloatingActionButton.small(
          heroTag: 'design',
          onPressed: () => _openCalendarDesign(currentMonth),
          backgroundColor: AppColors.primaryLavender,
          foregroundColor: AppColors.toneCharcoal,
          child: const Icon(Icons.palette_rounded, size: 20),
        ),
        const SizedBox(height: 10),
        // Day detail FAB
        FloatingActionButton(
          heroTag: 'detail',
          onPressed: () {
            _openDayDetail(selectedDate);
          },
          child: const Icon(Icons.calendar_today_rounded),
        ),
      ],
    );
  }
}
