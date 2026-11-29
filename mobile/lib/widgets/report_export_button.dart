import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/business_report.dart';

import 'report_export_dialog.dart';

class ReportExportButton extends StatelessWidget {
  final BusinessReport report;

  const ReportExportButton({super.key, required this.report});

  Future<void> openExportDialog(BuildContext context) async {
    final fileName = await showDialog<String>(
      context: context,
      barrierDismissible: false,

      builder: (_) => ReportExportDialog(report: report),
    );

    if (!context.mounted || fileName == null) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Export requested: $fileName')));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,

      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,

          padding: const EdgeInsets.symmetric(vertical: 16),
        ),

        onPressed: () => openExportDialog(context),

        icon: const Icon(Icons.download_rounded),

        label: const Text(
          'Export Business Report',

          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
