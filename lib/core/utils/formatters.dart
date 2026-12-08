import 'dart:math';
import 'package:intl/intl.dart';

/// Centralized display formatters for dates, currencies, file sizes, and status labels.
class Formatters {
  Formatters._();

  // ---------------------------------------------------------------------------
  // Date & Time Formatters
  // ---------------------------------------------------------------------------

  static final DateFormat _shortDateFormat =
      DateFormat('dd MMM yyyy'); // e.g. 17 Aug 2026
  static final DateFormat _fullDateFormat =
      DateFormat('MMMM dd, yyyy'); // e.g. August 17, 2026
  static final DateFormat _dateTimeFormat =
      DateFormat('dd MMM yyyy, hh:mm a'); // e.g. 17 Aug 2026, 10:30 AM
  static final DateFormat _timeFormat = DateFormat('hh:mm a'); // e.g. 10:30 AM
  static final DateFormat _isoDateFormat =
      DateFormat('yyyy-MM-dd'); // e.g. 2026-08-17
  static final DateFormat _monthYearFormat =
      DateFormat('MMM yyyy'); // e.g. Aug 2026

  /// Formats DateTime into short human readable string (e.g., '17 Aug 2026')
  static String formatDate(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;
    return _shortDateFormat.format(date.toLocal());
  }

  /// Parses ISO-8601 string and formats to short date
  static String formatIsoDate(String? isoString, {String fallback = '-'}) {
    if (isoString == null || isoString.isEmpty) return fallback;
    final parsed = DateTime.tryParse(isoString);
    return formatDate(parsed, fallback: fallback);
  }

  /// Formats DateTime into full string (e.g., 'August 17, 2026')
  static String formatFullDate(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;
    return _fullDateFormat.format(date.toLocal());
  }

  /// Formats DateTime into date and time (e.g., '17 Aug 2026, 10:30 AM')
  static String formatDateTime(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;
    return _dateTimeFormat.format(date.toLocal());
  }

  /// Formats DateTime into 12-hour time (e.g., '10:30 AM')
  static String formatTime(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;
    return _timeFormat.format(date.toLocal());
  }

  /// Formats DateTime into Month and Year (e.g., 'Aug 2026')
  static String formatMonthYear(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;
    return _monthYearFormat.format(date.toLocal());
  }

  /// Formats DateTime into ISO yyyy-MM-dd string
  static String toIsoDateString(DateTime date) {
    return _isoDateFormat.format(date);
  }

  /// Converts a timestamp to human-friendly relative time (e.g. 'Just now', '5m ago', 'Yesterday')
  static String timeAgo(DateTime? date, {String fallback = '-'}) {
    if (date == null) return fallback;

    final now = DateTime.now();
    final difference = now.difference(date.toLocal());

    if (difference.inSeconds < 45) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins ${mins == 1 ? "min" : "mins"} ago';
    } else if (difference.inHours < 24) {
      final hrs = difference.inHours;
      return '$hrs ${hrs == 1 ? "hr" : "hrs"} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return _shortDateFormat.format(date.toLocal());
    }
  }

  // ---------------------------------------------------------------------------
  // Currency & Number Formatters
  // ---------------------------------------------------------------------------

  /// Formats numeric amount into localized currency (e.g., '$45,000' or '₹12,50,000')
  static String formatCurrency(
    num? amount, {
    String currencySymbol = '\$',
    int decimalDigits = 0,
    String fallback = 'N/A',
  }) {
    if (amount == null) return fallback;
    final formatter = NumberFormat.currency(
      symbol: currencySymbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats USD amount
  static String formatUsd(num? amount) =>
      formatCurrency(amount, currencySymbol: '\$');

  /// Formats INR amount
  static String formatInr(num? amount) {
    if (amount == null) return 'N/A';
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Formats GBP amount
  static String formatGbp(num? amount) =>
      formatCurrency(amount, currencySymbol: '£');

  /// Formats EUR amount
  static String formatEur(num? amount) =>
      formatCurrency(amount, currencySymbol: '€');

  /// Formats compact numbers (e.g., 1.2K, 3.5M)
  static String formatCompactNumber(num? number, {String fallback = '0'}) {
    if (number == null) return fallback;
    return NumberFormat.compact().format(number);
  }

  // ---------------------------------------------------------------------------
  // File Size Formatters
  // ---------------------------------------------------------------------------

  /// Converts bytes to readable string (e.g., 1.45 MB, 320 KB)
  static String formatFileSize(int? bytes,
      {int decimals = 1, String fallback = '0 B'}) {
    if (bytes == null || bytes <= 0) return fallback;
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (log(bytes) / log(1024)).floor();
    final clampedIndex = i.clamp(0, suffixes.length - 1);
    final size = bytes / pow(1024, clampedIndex);
    return '${size.toStringAsFixed(decimals)} ${suffixes[clampedIndex]}';
  }

  // ---------------------------------------------------------------------------
  // Status and Enum Label Formatters
  // ---------------------------------------------------------------------------

  /// Formats snake_case or SCREAMING_SNAKE_CASE status codes to Title Case
  /// e.g. 'APPLICATION_SUBMITTED' -> 'Application Submitted'
  static String formatStatus(String? status, {String fallback = 'Unknown'}) {
    if (status == null || status.isEmpty) return fallback;
    return status
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }

  /// Formats academic level (e.g., 'BACHELORS' -> "Bachelor's Degree")
  static String formatDegreeLevel(String? level) {
    if (level == null) return 'N/A';
    switch (level.toUpperCase()) {
      case 'BACHELORS':
      case 'UG':
      case 'UNDERGRADUATE':
        return "Bachelor's Degree";
      case 'MASTERS':
      case 'PG':
      case 'POSTGRADUATE':
        return "Master's Degree";
      case 'PHD':
      case 'DOCTORATE':
        return 'Doctorate / Ph.D.';
      case 'DIPLOMA':
        return 'Diploma / Certificate';
      default:
        return formatStatus(level);
    }
  }
}
