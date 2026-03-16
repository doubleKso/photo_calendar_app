import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../theme/app_theme.dart';
import '../utils/mm_calendar_utils.dart';

class CalendarDesignScreen extends StatefulWidget {
  final DateTime currentMonth;

  const CalendarDesignScreen({super.key, required this.currentMonth});

  @override
  State<CalendarDesignScreen> createState() => _CalendarDesignScreenState();
}

class _CalendarDesignScreenState extends State<CalendarDesignScreen> {
  final GlobalKey _repaintKey = GlobalKey();
  final ImagePicker _picker = ImagePicker();

  File? _backgroundImage;
  late DateTime _previewMonth;
  bool _isSaving = false;

  int _selectedStyleIndex = 0;
  int _selectedPrintPresetIndex = 0;
  BoxFit _photoFit = BoxFit.cover;
  Alignment _photoAlignment = Alignment.center;
  double _photoOverlayOpacity = 0.28;
  double _photoSectionRatio = 0.56;
  double _cardRadius = 22;

  final List<_CalendarStyle> _styles = const [
    _CalendarStyle(
      name: 'Warm Editorial',
      gradient: [AppColors.toneSand, AppColors.toneOrange],
      textColor: AppColors.toneCharcoal,
      cellBg: Color(0x99FFF3E2),
      todayColor: AppColors.toneCharcoal,
    ),
    _CalendarStyle(
      name: 'Charcoal Classic',
      gradient: [Color(0xFF222222), Color(0xFF353535)],
      textColor: AppColors.toneCream,
      cellBg: Color(0x22FFFFFF),
      todayColor: AppColors.toneOrange,
    ),
    _CalendarStyle(
      name: 'Cream Minimal',
      gradient: [AppColors.toneCream, AppColors.toneSand],
      textColor: AppColors.toneCharcoal,
      cellBg: Color(0xCCFFFFFF),
      todayColor: AppColors.toneOrange,
    ),
    _CalendarStyle(
      name: 'Golden Dusk',
      gradient: [Color(0xFFFBAB57), Color(0xFFD88C41)],
      textColor: AppColors.toneCream,
      cellBg: Color(0x2BFFFFFF),
      todayColor: AppColors.toneCharcoal,
    ),
  ];

  final List<_PrintPreset> _printPresets = const [
    _PrintPreset(label: '4K Table (Recommended)', width: 3840, height: 2400),
    _PrintPreset(label: 'UHD 4K', width: 3840, height: 2160),
    _PrintPreset(label: 'A4 Landscape (300 DPI)', width: 3508, height: 2480),
    _PrintPreset(label: 'A3 Landscape (300 DPI)', width: 4961, height: 3508),
  ];

  @override
  void initState() {
    super.initState();
    _previewMonth = widget.currentMonth;
  }

  Future<void> _pickBackgroundImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      setState(() {
        _backgroundImage = File(picked.path);
      });
    }
  }

  Future<void> _clearBackgroundImage() async {
    if (!mounted) return;
    setState(() {
      _backgroundImage = null;
    });
  }

  Future<void> _saveCalendarImage() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final boundaryContext = _repaintKey.currentContext;
      if (boundaryContext == null) {
        throw Exception('Preview not ready yet.');
      }

      final boundary =
          boundaryContext.findRenderObject() as RenderRepaintBoundary;
      final preset = _printPresets[_selectedPrintPresetIndex];
      final pixelRatio = preset.width / boundary.size.width;

      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Could not encode image.');
      }

      final pngBytes = byteData.buffer.asUint8List();
      final directory = await getApplicationDocumentsDirectory();
      final monthStr = DateFormat('yyyy_MM').format(_previewMonth);
      final fileName =
          'calendar_${monthStr}_${preset.width}x${preset.height}.png';
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${preset.width}x${preset.height} PNG to ${file.path}',
          ),
          backgroundColor: AppColors.toneCharcoal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: AppColors.holidayColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preset = _printPresets[_selectedPrintPresetIndex];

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
              _buildTopBar(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${preset.label} • ${preset.width}x${preset.height}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildCalendarPreview(),
                      const SizedBox(height: 16),
                      _buildStylePicker(),
                      const SizedBox(height: 16),
                      _buildCustomizationPanel(),
                      const SizedBox(height: 16),
                      _buildActionButtons(),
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

  Widget _buildTopBar(BuildContext context) {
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
                    color: AppColors.toneCharcoal.withValues(alpha: 0.08),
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
          const Expanded(
            child: Text(
              'Calendar Print Designer',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _monthNavButton(
            icon: Icons.chevron_left_rounded,
            onTap: () {
              setState(() {
                _previewMonth = DateTime(
                  _previewMonth.year,
                  _previewMonth.month - 1,
                  1,
                );
              });
            },
          ),
          const SizedBox(width: 6),
          _monthNavButton(
            icon: Icons.chevron_right_rounded,
            onTap: () {
              setState(() {
                _previewMonth = DateTime(
                  _previewMonth.year,
                  _previewMonth.month + 1,
                  1,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _monthNavButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceSky,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildCalendarPreview() {
    final style = _styles[_selectedStyleIndex];
    final preset = _printPresets[_selectedPrintPresetIndex];
    final photoFlex = (_photoSectionRatio * 100).round().clamp(40, 72);
    final tableFlex = 100 - photoFlex;

    return RepaintBoundary(
      key: _repaintKey,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_cardRadius),
          boxShadow: [
            BoxShadow(
              color: style.gradient.first.withValues(alpha: 0.28),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_cardRadius),
          child: AspectRatio(
            aspectRatio: preset.aspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: style.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Expanded(flex: photoFlex, child: _buildPhotoSection(style)),
                  Expanded(flex: tableFlex, child: _buildCalendarTable(style)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection(_CalendarStyle style) {
    final monthName = DateFormat('MMMM yyyy').format(_previewMonth);
    final mmYear = MmCalendarUtils.getMyanmarYear(_previewMonth);
    final labelColor = _backgroundImage != null
        ? AppColors.toneCream
        : style.textColor;

    return GestureDetector(
      onTap: _pickBackgroundImage,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_backgroundImage != null)
            Image.file(
              _backgroundImage!,
              fit: _photoFit,
              alignment: _photoAlignment,
            )
          else
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.38),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 32,
                      color: style.textColor.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap to add background photo',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: style.textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_backgroundImage != null)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: _photoOverlayOpacity * 0.35),
                    Colors.black.withValues(alpha: _photoOverlayOpacity),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    monthName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: labelColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'ME $mmYear',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: labelColor.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarTable(_CalendarStyle style) {
    final firstDay = DateTime(_previewMonth.year, _previewMonth.month, 1);
    final lastDay = DateTime(_previewMonth.year, _previewMonth.month + 1, 0);
    final startWeekday = firstDay.weekday % 7;
    final totalCells = startWeekday + lastDay.day;
    final numRows = (totalCells / 7).ceil();
    final weekdays = const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final today = DateTime.now();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardPadding = (constraints.maxWidth * 0.02).clamp(8.0, 18.0);
        final headerFontSize = (constraints.maxHeight * 0.09).clamp(10.0, 16.0);
        final rowGap = (constraints.maxHeight * 0.012).clamp(1.0, 6.0);

        int dayNum = 1;

        return Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            children: [
              Row(
                children: weekdays.asMap().entries.map((entry) {
                  final isWeekend = entry.key == 0 || entry.key == 6;
                  return Expanded(
                    child: Center(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: headerFontSize,
                          fontWeight: FontWeight.w700,
                          color: isWeekend
                              ? AppColors.weekendColor
                              : style.textColor.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: rowGap),
              Expanded(
                child: Column(
                  children: List.generate(numRows, (row) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: row == numRows - 1 ? 0 : rowGap,
                        ),
                        child: Row(
                          children: List.generate(7, (col) {
                            final cellIndex = row * 7 + col;
                            final inMonth =
                                !(cellIndex < startWeekday ||
                                    dayNum > lastDay.day);

                            if (!inMonth) {
                              return const Expanded(child: SizedBox.shrink());
                            }

                            final date = DateTime(
                              _previewMonth.year,
                              _previewMonth.month,
                              dayNum,
                            );
                            final isToday =
                                date.year == today.year &&
                                date.month == today.month &&
                                date.day == today.day;
                            final isFullMoon = MmCalendarUtils.isFullMoon(date);
                            final isWeekend = col == 0 || col == 6;
                            final mmLabel = MmCalendarUtils.getShortMmLabel(
                              date,
                            );
                            dayNum++;

                            final cellColor = isToday
                                ? style.todayColor
                                : isFullMoon
                                ? AppColors.fullMoonColor.withValues(
                                    alpha: 0.32,
                                  )
                                : style.cellBg;
                            final todayTextColor =
                                style.todayColor.computeLuminance() > 0.45
                                ? AppColors.textPrimary
                                : AppColors.toneCream;

                            return Expanded(
                              child: LayoutBuilder(
                                builder: (context, cellConstraints) {
                                  final dayFont =
                                      (cellConstraints.maxHeight * 0.34).clamp(
                                        9.0,
                                        24.0,
                                      );
                                  final mmFont = (dayFont * 0.42).clamp(
                                    5.0,
                                    11.0,
                                  );

                                  return Container(
                                    margin: EdgeInsets.all(
                                      (cellConstraints.maxWidth * 0.02).clamp(
                                        1.0,
                                        3.0,
                                      ),
                                    ),
                                    decoration: BoxDecoration(
                                      color: cellColor,
                                      borderRadius: BorderRadius.circular(
                                        (cellConstraints.maxHeight * 0.14)
                                            .clamp(6.0, 14.0),
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${date.day}',
                                          style: TextStyle(
                                            fontSize: dayFont,
                                            fontWeight: isToday
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isToday
                                                ? todayTextColor
                                                : isWeekend
                                                ? AppColors.weekendColor
                                                : style.textColor,
                                          ),
                                        ),
                                        Text(
                                          mmLabel,
                                          style: TextStyle(
                                            fontSize: mmFont,
                                            color: isToday
                                                ? todayTextColor.withValues(
                                                    alpha: 0.82,
                                                  )
                                                : style.textColor.withValues(
                                                    alpha: 0.58,
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStylePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Theme Styles',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 68,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _styles.length,
            itemBuilder: (context, index) {
              final style = _styles[index];
              final isSelected = index == _selectedStyleIndex;

              return GestureDetector(
                onTap: () => setState(() => _selectedStyleIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 86,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: style.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 2.8)
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: style.gradient.first.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      style.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: style.textColor.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w700,
                        fontSize: 9,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCustomizationPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.toneCharcoal.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Print & Photo Controls',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedPrintPresetIndex,
            decoration: InputDecoration(
              labelText: 'Output Size',
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.toneCream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: List.generate(_printPresets.length, (index) {
              final preset = _printPresets[index];
              return DropdownMenuItem(
                value: index,
                child: Text(
                  '${preset.label} (${preset.width}x${preset.height})',
                ),
              );
            }),
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedPrintPresetIndex = value);
              }
            },
          ),
          const SizedBox(height: 10),
          _sliderRow(
            title: 'Photo Area',
            value: _photoSectionRatio,
            min: 0.42,
            max: 0.72,
            onChanged: (v) => setState(() => _photoSectionRatio = v),
          ),
          _sliderRow(
            title: 'Overlay Strength',
            value: _photoOverlayOpacity,
            min: 0,
            max: 0.6,
            onChanged: (v) => setState(() => _photoOverlayOpacity = v),
          ),
          _sliderRow(
            title: 'Corner Radius',
            value: _cardRadius,
            min: 8,
            max: 36,
            onChanged: (v) => setState(() => _cardRadius = v),
          ),
          const SizedBox(height: 6),
          const Text(
            'Photo Fit',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _choiceChip(
                label: 'Cover',
                selected: _photoFit == BoxFit.cover,
                onSelected: () => setState(() => _photoFit = BoxFit.cover),
              ),
              _choiceChip(
                label: 'Contain',
                selected: _photoFit == BoxFit.contain,
                onSelected: () => setState(() => _photoFit = BoxFit.contain),
              ),
              _choiceChip(
                label: 'Fill',
                selected: _photoFit == BoxFit.fill,
                onSelected: () => setState(() => _photoFit = BoxFit.fill),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Photo Position',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _choiceChip(
                label: 'Top',
                selected: _photoAlignment == Alignment.topCenter,
                onSelected: () =>
                    setState(() => _photoAlignment = Alignment.topCenter),
              ),
              _choiceChip(
                label: 'Center',
                selected: _photoAlignment == Alignment.center,
                onSelected: () =>
                    setState(() => _photoAlignment = Alignment.center),
              ),
              _choiceChip(
                label: 'Bottom',
                selected: _photoAlignment == Alignment.bottomCenter,
                onSelected: () =>
                    setState(() => _photoAlignment = Alignment.bottomCenter),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sliderRow({
    required String title,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    final normalized = ((value - min) / (max - min) * 100)
        .clamp(0, 100)
        .round();

    return Column(
      children: [
        Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '$normalized%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: 20,
          activeColor: AppColors.toneOrange,
          inactiveColor: AppColors.surfaceLavender,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _choiceChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.toneOrange,
      checkmarkColor: AppColors.toneCharcoal,
      backgroundColor: AppColors.surfaceSky,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.toneCharcoal : AppColors.textSecondary,
      ),
      side: BorderSide.none,
    );
  }

  Widget _buildActionButtons() {
    final preset = _printPresets[_selectedPrintPresetIndex];

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _actionButton(
                onTap: _pickBackgroundImage,
                icon: Icons.image_rounded,
                label: 'Add Photo',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.textPrimary,
                fullWidth: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                onTap: _backgroundImage == null ? null : _clearBackgroundImage,
                icon: Icons.delete_outline_rounded,
                label: 'Remove Photo',
                backgroundColor: AppColors.surfaceSky,
                foregroundColor: AppColors.textSecondary,
                fullWidth: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: _actionButton(
            onTap: _isSaving ? null : _saveCalendarImage,
            icon: _isSaving ? null : Icons.print_rounded,
            label: _isSaving
                ? 'Rendering...'
                : 'Export ${preset.width}x${preset.height}',
            backgroundColor: AppColors.toneCharcoal,
            foregroundColor: AppColors.toneCream,
            loading: _isSaving,
            fullWidth: true,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required VoidCallback? onTap,
    required String label,
    required Color backgroundColor,
    required Color foregroundColor,
    IconData? icon,
    bool loading = false,
    bool fullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.toneCharcoal.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foregroundColor,
                  ),
                )
              else if (icon != null)
                Icon(icon, size: 18, color: foregroundColor),
              if (loading || icon != null) const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarStyle {
  final String name;
  final List<Color> gradient;
  final Color textColor;
  final Color cellBg;
  final Color todayColor;

  const _CalendarStyle({
    required this.name,
    required this.gradient,
    required this.textColor,
    required this.cellBg,
    required this.todayColor,
  });
}

class _PrintPreset {
  final String label;
  final int width;
  final int height;

  const _PrintPreset({
    required this.label,
    required this.width,
    required this.height,
  });

  double get aspectRatio => width / height;
}
