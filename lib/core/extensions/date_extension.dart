/// Extension methods for DateTime
extension DateExtension on DateTime {
  /// Formats date as 'dd/MM/yyyy'
  String get toDateString {
    return '${day.toString().padLeft(2, '0')}/'
        '${month.toString().padLeft(2, '0')}/'
        '$year';
  }

  /// Formats date as 'yyyy-MM-dd'
  String get toIsoDateString {
    return '$year-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';
  }

  /// Formats time as 'HH:mm'
  String get toTimeString {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  /// Formats time as 'HH:mm:ss'
  String get toFullTimeString {
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}:'
        '${second.toString().padLeft(2, '0')}';
  }

  /// Formats as 'dd/MM/yyyy HH:mm'
  String get toDateTimeString {
    return '$toDateString $toTimeString';
  }

  /// Returns true if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Returns true if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Returns true if date is in the past
  bool get isPast => isBefore(DateTime.now());

  /// Returns true if date is in the future
  bool get isFuture => isAfter(DateTime.now());

  /// Returns the start of the day (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns the end of the day (23:59:59)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Returns the start of the month
  DateTime get startOfMonth => DateTime(year, month);

  /// Returns the end of the month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);

  /// Returns the start of the year
  DateTime get startOfYear => DateTime(year);

  /// Returns the end of the year
  DateTime get endOfYear => DateTime(year, 12, 31, 23, 59, 59, 999);

  /// Returns the age in years
  int get age {
    final now = DateTime.now();
    int age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }

  /// Returns relative time string (e.g., '2 hours ago')
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years year${years > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  /// Adds days to date
  DateTime addDays(int days) => add(Duration(days: days));

  /// Subtracts days from date
  DateTime subtractDays(int days) => subtract(Duration(days: days));

  /// Adds months to date
  DateTime addMonths(int months) => DateTime(year, month + months, day);

  /// Subtracts months from date
  DateTime subtractMonths(int months) => DateTime(year, month - months, day);

  /// Adds years to date
  DateTime addYears(int years) => DateTime(year + years, month, day);

  /// Subtracts years from date
  DateTime subtractYears(int years) => DateTime(year - years, month, day);

  /// Returns true if dates are the same day
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Returns true if dates are in the same month
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  /// Returns true if dates are in the same year
  bool isSameYear(DateTime other) {
    return year == other.year;
  }
}
