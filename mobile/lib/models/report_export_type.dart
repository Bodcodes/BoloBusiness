enum ReportExportType { complete, financial, udhaar, inventory }

extension ReportExportTypeExtension on ReportExportType {
  String get label {
    switch (this) {
      case ReportExportType.complete:
        return 'Complete Business Report';

      case ReportExportType.financial:
        return 'Financial Report';

      case ReportExportType.udhaar:
        return 'Udhaar Report';

      case ReportExportType.inventory:
        return 'Inventory Report';
    }
  }

  String get fileName {
    switch (this) {
      case ReportExportType.complete:
        return 'business_report';

      case ReportExportType.financial:
        return 'financial_report';

      case ReportExportType.udhaar:
        return 'udhaar_report';

      case ReportExportType.inventory:
        return 'inventory_report';
    }
  }
}
