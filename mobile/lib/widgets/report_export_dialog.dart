import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';

import '../models/business_report.dart';
import '../models/report_export_type.dart';

import '../providers/inventory_provider.dart';

import '../services/report_export_service.dart';

class ReportExportDialog extends StatefulWidget {
  final BusinessReport report;

  const ReportExportDialog({super.key, required this.report});

  @override
  State<ReportExportDialog> createState() => _ReportExportDialogState();
}

class _ReportExportDialogState extends State<ReportExportDialog> {
  ReportExportType selectedType = ReportExportType.complete;

  bool exporting = false;

  String? errorMessage;

  String descriptionFor(ReportExportType type) {
    switch (type) {
      case ReportExportType.complete:
        return 'Financial, Udhaar and inventory reports.';

      case ReportExportType.financial:
        return 'Sales, expenses and ledger performance.';

      case ReportExportType.udhaar:
        return 'Customer credit and repayment statistics.';

      case ReportExportType.inventory:
        return 'Product quantities, prices and valuations.';
    }
  }

  Future<void> export() async {
    if (exporting) return;

    setState(() {
      exporting = true;
      errorMessage = null;
    });

    final inventory = context.read<InventoryProvider>();

    try {
      final fileName = await ReportExportService().exportReport(
        report: widget.report,
        inventory: inventory,
        type: selectedType,
      );

      if (!mounted) return;

      Navigator.pop(context, fileName);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        exporting = false;

        errorMessage = 'Could not export the report. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !exporting,

      child: AlertDialog(
        title: const Text('Export Report'),

        content: SizedBox(
          width: 420,

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Select the report you want to export.',
                  style: TextStyle(color: AppColors.textLight),
                ),

                const SizedBox(height: 16),

                ...ReportExportType.values.map(
                  (type) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),

                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),

                      onTap: exporting
                          ? null
                          : () {
                              setState(() {
                                selectedType = type;
                              });
                            },

                      child: Container(
                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: selectedType == type
                              ? AppColors.lightGreen
                              : Colors.white,

                          borderRadius: BorderRadius.circular(14),

                          border: Border.all(
                            color: selectedType == type
                                ? AppColors.green
                                : const Color(0xFFE2E8F0),
                          ),
                        ),

                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Icon(
                              selectedType == type
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,

                              color: selectedType == type
                                  ? AppColors.green
                                  : AppColors.textLight,
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    type.label,

                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.navy,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    descriptionFor(type),

                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Row(
                  children: [
                    Icon(Icons.description_outlined, color: AppColors.green),

                    SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        'File format: CSV',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                const Text(
                  'Compatible with Excel and Google Sheets. '
                  'Exported files contain business information. '
                  'Store and share them carefully.',

                  style: TextStyle(fontSize: 12, color: AppColors.textLight),
                ),

                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),

                    child: Text(
                      errorMessage!,

                      style: const TextStyle(color: AppColors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),

        actions: [
          TextButton(
            onPressed: exporting ? null : () => Navigator.pop(context),

            child: const Text('Cancel'),
          ),

          FilledButton.icon(
            onPressed: exporting ? null : export,

            icon: exporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.download),

            label: Text(exporting ? 'Exporting...' : 'Export CSV'),
          ),
        ],
      ),
    );
  }
}
