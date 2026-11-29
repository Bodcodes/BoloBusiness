import 'package:flutter_test/flutter_test.dart';

import 'package:bolobusiness/services/report_export_service.dart';

void main() {
  final service = ReportExportService();

  group('CSV export tests', () {
    test('Plain text is encoded correctly', () {
      expect(service.encodeCell('Rice'), '"Rice"');
    });

    test('Numeric values remain numeric', () {
      expect(service.encodeCell(5000), '5000');
    });

    test('Negative numeric values remain numeric', () {
      expect(service.encodeCell(-500), '-500');
    });

    test('Commas inside text are preserved', () {
      expect(service.encodeCell('Rice, Wheat'), '"Rice, Wheat"');
    });

    test('Quotation marks are escaped', () {
      expect(service.encodeCell('Premium "Rice"'), '"Premium ""Rice"""');
    });

    test('Bengali text is preserved', () {
      expect(service.encodeCell('চাল'), '"চাল"');
    });

    test('Hindi text is preserved', () {
      expect(service.encodeCell('चावल'), '"चावल"');
    });

    test('Formula injection is neutralized', () {
      expect(service.encodeCell('=1+1'), "\"'=1+1\"");
    });

    test('Leading whitespace formula is neutralized', () {
      expect(service.encodeCell('  =1+1'), "\"'  =1+1\"");
    });

    test('Null values become empty cells', () {
      expect(service.encodeCell(null), '');
    });

    test('Multiple CSV rows are encoded correctly', () {
      final result = service.encodeRows([
        ['Product', 'Quantity'],
        ['Rice', 50],
        ['Milk', 10],
      ]);

      expect(
        result,
        '"Product","Quantity"\r\n'
        '"Rice",50\r\n'
        '"Milk",10',
      );
    });
  });
}
