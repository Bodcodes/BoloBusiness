import 'package:flutter_test/flutter_test.dart';

import 'package:bolobusiness/models/report_period.dart';

void main() {
  final now = DateTime(2026, 11, 29, 12, 30);

  group('Report period tests', () {
    test('Today includes all activity today', () {
      final range = ReportDateRange.fromPeriod(ReportPeriod.today, now: now);

      expect(range.start, DateTime(2026, 11, 29));

      expect(range.endExclusive, DateTime(2026, 11, 30));

      expect(range.contains(DateTime(2026, 11, 29, 23, 59)), isTrue);

      expect(range.contains(DateTime(2026, 11, 30)), isFalse);
    });

    test('Yesterday uses the previous calendar day', () {
      final range = ReportDateRange.fromPeriod(
        ReportPeriod.yesterday,
        now: now,
      );

      expect(range.start, DateTime(2026, 11, 28));

      expect(range.endExclusive, DateTime(2026, 11, 29));
    });

    test('This week starts on Monday', () {
      final range = ReportDateRange.fromPeriod(ReportPeriod.thisWeek, now: now);

      expect(range.start, DateTime(2026, 11, 23));
    });

    test('This month starts on the first day', () {
      final range = ReportDateRange.fromPeriod(
        ReportPeriod.thisMonth,
        now: now,
      );

      expect(range.start, DateTime(2026, 11, 1));
    });

    test('This year starts on January 1', () {
      final range = ReportDateRange.fromPeriod(ReportPeriod.thisYear, now: now);

      expect(range.start, DateTime(2026, 1, 1));
    });

    test('Custom range includes the final day', () {
      final range = ReportDateRange.fromPeriod(
        ReportPeriod.custom,
        customStart: DateTime(2026, 11, 10),
        customEnd: DateTime(2026, 11, 15),
      );

      expect(range.contains(DateTime(2026, 11, 15, 23, 59)), isTrue);

      expect(range.contains(DateTime(2026, 11, 16)), isFalse);
    });

    test('Invalid custom date range is rejected', () {
      expect(
        () => ReportDateRange.fromPeriod(
          ReportPeriod.custom,
          customStart: DateTime(2026, 11, 20),
          customEnd: DateTime(2026, 11, 10),
        ),
        throwsArgumentError,
      );
    });

    test('Leap year date boundary works', () {
      final range = ReportDateRange.fromPeriod(
        ReportPeriod.today,
        now: DateTime(2028, 2, 29),
      );

      expect(range.endExclusive, DateTime(2028, 3, 1));
    });

    test('Year boundary works correctly', () {
      final range = ReportDateRange.fromPeriod(
        ReportPeriod.yesterday,
        now: DateTime(2027, 1, 1),
      );

      expect(range.start, DateTime(2026, 12, 31));
    });
  });
}
