import 'package:myanmar_calendar_dart/myanmar_calendar_dart.dart';

/// Month names for Myanmar calendar months
const _monthNames = {
  0: 'First Waso',
  1: 'Tagu',
  2: 'Kason',
  3: 'Nayon',
  4: 'Waso',
  5: 'Wagaung',
  6: 'Tawthalin',
  7: 'Thadingyut',
  8: 'Tazaungmon',
  9: 'Nadaw',
  10: 'Pyatho',
  11: 'Tabodwe',
  12: 'Tabaung',
  13: 'Late Tagu',
  14: 'Late Kason',
};

class MmCalendarUtils {
  /// Get MyanmarDateTime for a given DateTime
  static MyanmarDateTime getMyanmarDateTime(DateTime date) {
    return MyanmarDateTime.fromDateTime(date);
  }

  /// Get Myanmar month name from month number
  static String getMonthName(int month) {
    return _monthNames[month] ?? 'Unknown';
  }

  /// Get formatted Myanmar date string
  static String getMyanmarDateString(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    final monthName = getMonthName(mdt.myanmarMonth);
    return '$monthName ${_getMoonPhaseLabel(mdt)}';
  }

  /// Get Myanmar year
  static int getMyanmarYear(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    return mdt.myanmarYear;
  }

  /// Get Myanmar month name for a date
  static String getMyanmarMonthName(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    return getMonthName(mdt.myanmarMonth);
  }

  /// Get moon phase label
  static String _getMoonPhaseLabel(MyanmarDateTime mdt) {
    final fd = mdt.fortnightDay;
    if (mdt.isFullMoon) {
      return 'Full Moon';
    } else if (mdt.isNewMoon) {
      return 'New Moon';
    } else if (mdt.isWaxing) {
      return 'Waxing $fd';
    } else {
      return 'Waning $fd';
    }
  }

  /// Get day string (moon phase + fortnight day)
  static String getMyanmarDayString(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    return _getMoonPhaseLabel(mdt);
  }

  /// Check if it's a full moon day
  static bool isFullMoon(DateTime date) {
    return getMyanmarDateTime(date).isFullMoon;
  }

  /// Check if it's a new moon day
  static bool isNewMoon(DateTime date) {
    return getMyanmarDateTime(date).isNewMoon;
  }

  /// Get moon phase emoji
  static String getMoonPhaseEmoji(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    if (mdt.isWaxing) return '🌒';
    if (mdt.isFullMoon) return '🌕';
    if (mdt.isWaning) return '🌖';
    return '🌑'; // new moon
  }

  /// Get moon phase name
  static String getMoonPhaseName(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    if (mdt.isWaxing) return 'Waxing';
    if (mdt.isFullMoon) return 'Full Moon';
    if (mdt.isWaning) return 'Waning';
    return 'New Moon';
  }

  /// Get holiday list for a date
  static List<String> getHolidays(DateTime date) {
    try {
      final mdt = getMyanmarDateTime(date);
      return mdt.allHolidays;
    } catch (_) {
      return [];
    }
  }

  /// Check if a date has holidays
  static bool hasHoliday(DateTime date) {
    return getHolidays(date).isNotEmpty;
  }

  /// Get full date info for display
  static Map<String, dynamic> getFullDateInfo(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    final holidays = getHolidays(date);

    return {
      'mdt': mdt,
      'moonPhaseEmoji': getMoonPhaseEmoji(date),
      'moonPhaseName': getMoonPhaseName(date),
      'mmDateString': getMyanmarDateString(date),
      'mmMonthName': getMonthName(mdt.myanmarMonth),
      'mmYear': mdt.myanmarYear,
      'holidays': holidays,
      'hasHoliday': holidays.isNotEmpty,
      'isFullMoon': mdt.isFullMoon,
      'isNewMoon': mdt.isNewMoon,
      'fortnightDay': mdt.fortnightDay,
      'sabbath': mdt.sabbath,
      'yatyaza': mdt.yatyaza,
      'pyathada': mdt.pyathada,
      'mahabote': mdt.mahabote,
      'nakhat': mdt.nakhat,
      'nagahle': mdt.nagahle,
    };
  }

  /// Get short Myanmar date label for calendar cells
  static String getShortMmLabel(DateTime date) {
    final mdt = getMyanmarDateTime(date);
    if (mdt.isFullMoon) return '🌕';
    if (mdt.isNewMoon) return '🌑';
    final fd = mdt.fortnightDay;
    if (mdt.isWaxing) return 'ᩅ$fd';
    return 'ᩃ$fd';
  }

  /// Myanmar weekday name
  static String getMyanmarWeekday(int weekday) {
    const names = [
      'တနင်္လာ', // Monday
      'အင်္ဂါ',   // Tuesday
      'ဗုဒ္ဓဟူး',   // Wednesday
      'ကြာသပတေး',  // Thursday
      'သောကြာ',   // Friday
      'စနေ',     // Saturday
      'တနင်္ဂနွေ',   // Sunday
    ];
    return names[(weekday - 1) % 7];
  }
}
