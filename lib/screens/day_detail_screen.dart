import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../utils/mm_calendar_utils.dart';

class DayDetailScreen extends StatefulWidget {
  final DateTime date;

  const DayDetailScreen({super.key, required this.date});

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen>
    with TickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = MmCalendarUtils.getFullDateInfo(widget.date);
    final holidays = info['holidays'] as List<String>;
    final dayName = DateFormat('EEEE').format(widget.date);
    final dateStr = DateFormat('d MMMM yyyy').format(widget.date);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bgLight, Color(0xFFDADFEA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildDateHero(dayName, dateStr, info),
                      const SizedBox(height: 16),
                      _buildMyanmarDateCard(info),
                      const SizedBox(height: 12),
                      _buildMoonPhaseCard(info),
                      if (holidays.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildHolidaysCard(holidays),
                      ],
                      const SizedBox(height: 12),
                      _buildAstroCard(info),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.toneCharcoal.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Day Details ✨',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateHero(
    String dayName,
    String dateStr,
    Map<String, dynamic> info,
  ) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animController,
              curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
            ),
          ),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _animController,
          curve: const Interval(0.0, 0.5),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.headerGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.toneCharcoal.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '${widget.date.day}',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                dayName,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dateStr,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  info['mmDateString'] as String,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyanmarDateCard(Map<String, dynamic> info) {
    return _animatedCard(
      delay: 0.15,
      child: _infoCard(
        icon: '📅',
        title: 'Myanmar Date',
        children: [
          _infoRow('Month', info['mmMonthName'] as String),
          _infoRow('Day', MmCalendarUtils.getMyanmarDayString(widget.date)),
          _infoRow('Year', '${info['mmYear']}'),
          _infoRow(
            'Weekday',
            MmCalendarUtils.getMyanmarWeekday(widget.date.weekday),
          ),
        ],
      ),
    );
  }

  Widget _buildMoonPhaseCard(Map<String, dynamic> info) {
    final moonEmoji = info['moonPhaseEmoji'] as String;
    final moonName = info['moonPhaseName'] as String;

    return _animatedCard(
      delay: 0.3,
      child: _infoCard(
        icon: moonEmoji,
        title: 'Moon Phase',
        children: [
          Center(
            child: Column(
              children: [
                Text(moonEmoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  moonName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fortnight Day ${info['fortnightDay']}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHolidaysCard(List<String> holidays) {
    return _animatedCard(
      delay: 0.45,
      child: _infoCard(
        icon: '🎉',
        title: 'Holidays',
        children: holidays
            .map(
              (h) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfacePeach,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Text('🏮', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        h,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildAstroCard(Map<String, dynamic> info) {
    final items = <MapEntry<String, String>>[];

    final sabbath = info['sabbath'] as String;
    final yatyaza = info['yatyaza'] as String;
    final pyathada = info['pyathada'] as String;
    final mahabote = info['mahabote'] as String;
    final nakhat = info['nakhat'] as String;
    final nagahle = info['nagahle'] as String;

    if (sabbath.isNotEmpty) {
      items.add(MapEntry('Sabbath', '🙏 $sabbath'));
    }
    if (yatyaza.isNotEmpty) {
      items.add(MapEntry('Yatyaza', '⭐ $yatyaza'));
    }
    if (pyathada.isNotEmpty) {
      items.add(MapEntry('Pyathada', '⚡ $pyathada'));
    }
    if (mahabote.isNotEmpty) {
      items.add(MapEntry('Mahabote', '🔮 $mahabote'));
    }
    if (nakhat.isNotEmpty) {
      items.add(MapEntry('Nakhat', '💫 $nakhat'));
    }
    if (nagahle.isNotEmpty) {
      items.add(MapEntry('Nagahle', '🐉 $nagahle'));
    }

    if (items.isEmpty) {
      items.add(const MapEntry('Status', 'No special astrological day'));
    }

    return _animatedCard(
      delay: 0.55,
      child: _infoCard(
        icon: '🔮',
        title: 'Astrology',
        children: items.map((e) => _infoRow(e.key, e.value)).toList(),
      ),
    );
  }

  Widget _animatedCard({required double delay, required Widget child}) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _animController,
              curve: Interval(
                delay,
                (delay + 0.4).clamp(0, 1),
                curve: Curves.easeOutCubic,
              ),
            ),
          ),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _animController,
          curve: Interval(delay, (delay + 0.4).clamp(0, 1)),
        ),
        child: child,
      ),
    );
  }

  Widget _infoCard({
    required String icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.toneCream,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.toneCharcoal.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
