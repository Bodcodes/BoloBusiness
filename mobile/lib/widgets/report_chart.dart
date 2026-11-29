import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../core/app_colors.dart';
import '../models/chart_data.dart';

enum ReportChartMode { salesExpenses, surplus, udhaar }

class ReportChart extends StatefulWidget {
  final List<ReportChartPoint> points;
  final ChartGrouping grouping;

  const ReportChart({super.key, required this.points, required this.grouping});

  @override
  State<ReportChart> createState() => _ReportChartState();
}

class _ReportChartState extends State<ReportChart> {
  ReportChartMode mode = ReportChartMode.salesExpenses;

  final currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  final compact = NumberFormat.compact(locale: 'en_IN');

  String get groupingLabel {
    switch (widget.grouping) {
      case ChartGrouping.daily:
        return 'Daily activity';

      case ChartGrouping.weekly:
        return 'Weekly activity';

      case ChartGrouping.monthly:
        return 'Monthly activity';
    }
  }

  List<double> valuesForPoint(ReportChartPoint point) {
    switch (mode) {
      case ReportChartMode.salesExpenses:
        return [point.sales, point.expenses];

      case ReportChartMode.surplus:
        return [point.ledgerSurplus];

      case ReportChartMode.udhaar:
        return [point.creditGiven, point.repayments];
    }
  }

  List<Color> get chartColors {
    switch (mode) {
      case ReportChartMode.salesExpenses:
        return [AppColors.green, AppColors.red];

      case ReportChartMode.surplus:
        return [AppColors.green];

      case ReportChartMode.udhaar:
        return [AppColors.orange, AppColors.green];
    }
  }

  List<String> get chartLabels {
    switch (mode) {
      case ReportChartMode.salesExpenses:
        return ['Sales', 'Expenses'];

      case ReportChartMode.surplus:
        return ['Ledger surplus'];

      case ReportChartMode.udhaar:
        return ['Credit given', 'Repayments'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = widget.points.expand(valuesForPoint).toList();

    final hasActivity = values.any((value) => value != 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Business Analytics',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            groupingLabel,
            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
          ),
          const SizedBox(height: 16),

          // CHART MODE SELECTOR
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              buildModeChip('Sales & Expenses', ReportChartMode.salesExpenses),
              buildModeChip('Surplus', ReportChartMode.surplus),
              buildModeChip('Udhaar', ReportChartMode.udhaar),
            ],
          ),

          const SizedBox(height: 16),

          // CHART LEGEND
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: List.generate(
              chartLabels.length,
              (index) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: chartColors[index],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    chartLabels[index],
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          if (mode == ReportChartMode.surplus)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Red bars indicate negative surplus.',
                style: TextStyle(fontSize: 11, color: AppColors.textLight),
              ),
            ),

          const SizedBox(height: 24),

          if (widget.points.isEmpty || !hasActivity)
            const SizedBox(
              height: 220,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart, size: 54, color: AppColors.textLight),
                    SizedBox(height: 12),
                    Text(
                      'No nonzero activity to display',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            )
          else
            buildChart(values),

          const SizedBox(height: 8),

          const Text(
            'Tap a bar to view its exact amount.',
            style: TextStyle(fontSize: 11, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget buildModeChip(String label, ReportChartMode chartMode) {
    return ChoiceChip(
      label: Text(label),
      selected: mode == chartMode,
      selectedColor: AppColors.lightGreen,
      onSelected: (_) {
        setState(() {
          mode = chartMode;
        });
      },
    );
  }

  Widget buildChart(List<double> values) {
    final highest = values.fold<double>(0, (a, b) => math.max(a, b));

    final lowest = values.fold<double>(0, (a, b) => math.min(a, b));

    final span = highest - lowest;

    final interval = span > 0 ? span / 4 : 1.0;

    final maxY = highest > 0 ? highest + interval : interval;

    final minY = lowest < 0 ? lowest - interval : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidth = math.max(
          constraints.maxWidth,
          widget.points.length * 62.0 + 65,
        );

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: chartWidth,
            height: 260,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,

                minY: minY,
                maxY: maxY,

                borderData: FlBorderData(show: false),

                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (_) {
                    return const FlLine(
                      color: Color(0xFFE2E8F0),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    );
                  },
                ),

                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      interval: interval,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '₹${compact.format(value)}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textLight,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();

                        if (index < 0 || index >= widget.points.length) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            widget.points[index].label,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textLight,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final point = widget.points[group.x];

                      return BarTooltipItem(
                        '${point.label}\n'
                        '${chartLabels[rodIndex]}\n'
                        '${currency.format(rod.toY)}',
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),

                barGroups: List.generate(widget.points.length, (index) {
                  final point = widget.points[index];
                  final amounts = valuesForPoint(point);

                  return BarChartGroupData(
                    x: index,
                    barsSpace: 5,
                    barRods: List.generate(amounts.length, (rodIndex) {
                      final amount = amounts[rodIndex];

                      return BarChartRodData(
                        toY: amount,
                        width: 15,
                        color: amount < 0
                            ? AppColors.red
                            : chartColors[rodIndex],
                        borderRadius: BorderRadius.circular(4),
                      );
                    }),
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }
}
