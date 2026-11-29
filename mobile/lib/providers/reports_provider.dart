import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/business_report.dart';
import '../models/business_insight.dart';
import '../models/report_period.dart';
import '../models/report_comparison.dart';
import '../models/chart_data.dart';

import '../services/report_service.dart';
import '../services/insight_service.dart';

import 'business_provider.dart';
import 'inventory_provider.dart';

class ReportsProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  final InsightService _insightService = InsightService();

  BusinessProvider? _business;
  InventoryProvider? _inventory;

  ReportPeriod _selectedPeriod = ReportPeriod.thisWeek;

  DateTime? _customStart;
  DateTime? _customEnd;

  BusinessReport? _report;
  ReportComparison? _comparison;

  List<BusinessInsight> _insights = [];

  List<ReportChartPoint> _chartPoints = [];

  ChartGrouping _chartGrouping = ChartGrouping.daily;

  bool _isLoading = false;

  String? _error;

  // GETTERS

  ReportPeriod get selectedPeriod => _selectedPeriod;

  DateTime? get customStart => _customStart;

  DateTime? get customEnd => _customEnd;

  BusinessReport? get report => _report;

  ReportComparison? get comparison => _comparison;

  bool get isLoading => _isLoading;

  String? get error => _error;

  ChartGrouping get chartGrouping => _chartGrouping;

  List<BusinessInsight> get insights => List.unmodifiable(_insights);

  List<ReportChartPoint> get chartPoints => List.unmodifiable(_chartPoints);

  List<BusinessInsight> get criticalInsights => _insights
      .where((insight) => insight.type == InsightType.critical)
      .toList();

  List<BusinessInsight> get warningInsights => _insights
      .where((insight) => insight.type == InsightType.warning)
      .toList();

  List<BusinessInsight> get positiveInsights => _insights
      .where((insight) => insight.type == InsightType.positive)
      .toList();

  // CONNECT DATA PROVIDERS

  void connectProviders({
    required BusinessProvider business,
    required InventoryProvider inventory,
  }) {
    if (identical(_business, business) && identical(_inventory, inventory)) {
      return;
    }

    _business?.removeListener(_onDataChanged);
    _inventory?.removeListener(_onDataChanged);

    _business = business;
    _inventory = inventory;

    _business!.addListener(_onDataChanged);
    _inventory!.addListener(_onDataChanged);

    refreshReport();
  }

  void _onDataChanged() {
    if (_business == null || _inventory == null) {
      return;
    }

    if (_business!.isLoading || _inventory!.isLoading) {
      return;
    }

    refreshReport();
  }

  // CHANGE REPORTING PERIOD

  void setPeriod(ReportPeriod period) {
    if (period == ReportPeriod.custom &&
        (_customStart == null || _customEnd == null)) {
      return;
    }

    _selectedPeriod = period;

    refreshReport();
  }

  void setCustomRange({required DateTime start, required DateTime end}) {
    final startDate = DateTime(start.year, start.month, start.day);

    final endDate = DateTime(end.year, end.month, end.day);

    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    if (endDate.isBefore(startDate)) {
      throw ArgumentError('End date cannot be before start date.');
    }

    if (endDate.isAfter(today)) {
      throw ArgumentError('Report dates cannot be in the future.');
    }

    _customStart = startDate;
    _customEnd = endDate;

    _selectedPeriod = ReportPeriod.custom;

    refreshReport();
  }

  // PREVIOUS PERIOD

  ReportDateRange? _getPreviousRange(ReportDateRange current) {
    if (_selectedPeriod == ReportPeriod.allTime) {
      return null;
    }

    final start = current.start;
    final end = current.endExclusive;

    final startUtc = DateTime.utc(start.year, start.month, start.day);

    final endUtc = DateTime.utc(end.year, end.month, end.day);

    final days = endUtc.difference(startUtc).inDays;

    if (days <= 0) return null;

    return ReportDateRange(
      start: DateTime(start.year, start.month, start.day - days),
      endExclusive: start,
    );
  }

  // GENERATE REPORT

  void refreshReport() {
    if (_business == null || _inventory == null) {
      return;
    }

    if (_business!.isLoading || _inventory!.isLoading) {
      _isLoading = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;

    try {
      final dateRange = ReportDateRange.fromPeriod(
        _selectedPeriod,
        customStart: _customStart,
        customEnd: _customEnd,
      );

      _report = _reportService.generateReport(
        business: _business!,
        inventory: _inventory!,
        dateRange: dateRange,
      );

      final previousRange = _getPreviousRange(dateRange);

      if (previousRange != null) {
        final previousReport = _reportService.generateReport(
          business: _business!,
          inventory: _inventory!,
          dateRange: previousRange,
        );

        _comparison = ReportComparison(
          current: _report!,
          previous: previousReport,
        );
      } else {
        _comparison = null;
      }

      _insights = _insightService.generateInsights(
        report: _report!,
        comparison: _comparison,
      );

      _prepareChartData();
    } catch (_) {
      _error = 'Could not generate the business report.';

      _report = null;
      _comparison = null;
      _insights = [];
      _chartPoints = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CHART DATA PREPARATION

  void _prepareChartData() {
    final report = _report;

    if (report == null) {
      _chartPoints = [];
      return;
    }

    DateTime start = report.dateRange.start;

    final end = report.dateRange.endExclusive;

    if (_selectedPeriod == ReportPeriod.allTime) {
      if (report.dailyReports.isEmpty) {
        _chartPoints = [];
        return;
      }

      start = report.dailyReports.first.date;
    }

    final days = DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

    if (days <= 31) {
      _chartGrouping = ChartGrouping.daily;
    } else if (days <= 120) {
      _chartGrouping = ChartGrouping.weekly;
    } else {
      _chartGrouping = ChartGrouping.monthly;
    }

    final buckets = <DateTime, _ChartAccumulator>{};

    DateTime bucketStart(DateTime date) {
      switch (_chartGrouping) {
        case ChartGrouping.daily:
          return DateTime(date.year, date.month, date.day);

        case ChartGrouping.weekly:
          return DateTime(date.year, date.month, date.day - (date.weekday - 1));

        case ChartGrouping.monthly:
          return DateTime(date.year, date.month, 1);
      }
    }

    DateTime nextBucket(DateTime date) {
      switch (_chartGrouping) {
        case ChartGrouping.daily:
          return DateTime(date.year, date.month, date.day + 1);

        case ChartGrouping.weekly:
          return DateTime(date.year, date.month, date.day + 7);

        case ChartGrouping.monthly:
          return DateTime(date.year, date.month + 1, 1);
      }
    }

    // CREATE EMPTY CHART BUCKETS

    DateTime cursor = bucketStart(start);

    while (cursor.isBefore(end)) {
      buckets[cursor] = _ChartAccumulator();

      cursor = nextBucket(cursor);
    }

    // INSERT ACTUAL BUSINESS DATA

    for (final day in report.dailyReports) {
      final key = bucketStart(day.date);

      final bucket = buckets.putIfAbsent(key, () => _ChartAccumulator());

      bucket.salesPaise += (day.sales * 100).round();

      bucket.expensesPaise += (day.expenses * 100).round();

      bucket.creditPaise += (day.creditGiven * 100).round();

      bucket.repaymentPaise += (day.repayments * 100).round();

      bucket.transactionCount += day.transactionCount;
    }

    // CONVERT BUCKETS TO CHART POINTS

    final points = buckets.entries.map((entry) {
      final date = entry.key;
      final data = entry.value;

      String label;

      switch (_chartGrouping) {
        case ChartGrouping.daily:
          label = DateFormat('dd MMM').format(date);
          break;

        case ChartGrouping.weekly:
          label = DateFormat('dd MMM').format(date);
          break;

        case ChartGrouping.monthly:
          label = DateFormat('MMM yy').format(date);
          break;
      }

      return ReportChartPoint(
        date: date,
        label: label,
        sales: data.salesPaise / 100,
        expenses: data.expensesPaise / 100,
        creditGiven: data.creditPaise / 100,
        repayments: data.repaymentPaise / 100,
        transactionCount: data.transactionCount,
      );
    }).toList();

    points.sort((a, b) => a.date.compareTo(b.date));

    _chartPoints = points;
  }

  // CLEANUP

  @override
  void dispose() {
    _business?.removeListener(_onDataChanged);

    _inventory?.removeListener(_onDataChanged);

    super.dispose();
  }
}

class _ChartAccumulator {
  int salesPaise = 0;
  int expensesPaise = 0;
  int creditPaise = 0;
  int repaymentPaise = 0;
  int transactionCount = 0;
}
