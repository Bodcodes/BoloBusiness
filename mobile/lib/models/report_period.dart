enum ReportPeriod {
  today,
  yesterday,
  thisWeek,
  thisMonth,
  thisYear,
  allTime,
  custom,
}

extension ReportPeriodExtension on ReportPeriod {
  String get label {
    switch (this) {
      case ReportPeriod.today:
        return 'Today';

      case ReportPeriod.yesterday:
        return 'Yesterday';

      case ReportPeriod.thisWeek:
        return 'This Week';

      case ReportPeriod.thisMonth:
        return 'This Month';

      case ReportPeriod.thisYear:
        return 'This Year';

      case ReportPeriod.allTime:
        return 'All Time';

      case ReportPeriod.custom:
        return 'Custom Range';
    }
  }
}

class ReportDateRange {
  final DateTime start;
  final DateTime endExclusive;

  ReportDateRange({required this.start, required this.endExclusive}) {
    if (!endExclusive.isAfter(start)) {
      throw ArgumentError('Invalid report date range');
    }
  }

  DateTime get endDate {
    return endExclusive.subtract(const Duration(microseconds: 1));
  }

  bool contains(DateTime date) {
    final localDate = date.toLocal();

    return !localDate.isBefore(start) && localDate.isBefore(endExclusive);
  }

  factory ReportDateRange.fromPeriod(
    ReportPeriod period, {
    DateTime? now,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final current = (now ?? DateTime.now()).toLocal();

    final today = DateTime(current.year, current.month, current.day);

    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    switch (period) {
      case ReportPeriod.today:
        return ReportDateRange(start: today, endExclusive: tomorrow);

      case ReportPeriod.yesterday:
        return ReportDateRange(
          start: DateTime(today.year, today.month, today.day - 1),
          endExclusive: today,
        );

      case ReportPeriod.thisWeek:
        final monday = DateTime(
          today.year,
          today.month,
          today.day - (today.weekday - 1),
        );

        return ReportDateRange(start: monday, endExclusive: tomorrow);

      case ReportPeriod.thisMonth:
        return ReportDateRange(
          start: DateTime(today.year, today.month, 1),
          endExclusive: tomorrow,
        );

      case ReportPeriod.thisYear:
        return ReportDateRange(
          start: DateTime(today.year, 1, 1),
          endExclusive: tomorrow,
        );

      case ReportPeriod.allTime:
        return ReportDateRange(start: DateTime(1900), endExclusive: tomorrow);

      case ReportPeriod.custom:
        if (customStart == null || customEnd == null) {
          throw ArgumentError('Custom dates are required');
        }

        final start = customStart.toLocal();
        final end = customEnd.toLocal();

        return ReportDateRange(
          start: DateTime(start.year, start.month, start.day),
          endExclusive: DateTime(end.year, end.month, end.day + 1),
        );
    }
  }
}
