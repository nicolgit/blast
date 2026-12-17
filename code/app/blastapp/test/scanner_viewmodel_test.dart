import 'package:auto_route/auto_route.dart';
import 'package:blastapp/ViewModel/scanner_viewmodel.dart';
import 'package:blastmodel/blastcard.dart';
import 'package:blastmodel/blastdocument.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:blastmodel/currentfile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

void main() {
  setUp(() {
    CurrentFileService().currentFileDocument = BlastDocument();
  });

  tearDown(() {
    CurrentFileService().currentFileDocument = null;
  });

  for (final (name, formats, value, style) in [
    ('QR scan', [BarcodeFormat.qrCode], 'https://example.com/member', BlastFeaturedContentStyle.qrcode),
    ('barcode scan', [BarcodeFormat.ean13], '1234567890128', BlastFeaturedContentStyle.barcode),
    (
      'same value changing from barcode to QR',
      [BarcodeFormat.code128, BarcodeFormat.qrCode],
      '1234567890128',
      BlastFeaturedContentStyle.qrcode,
    ),
    (
      'same value changing from QR to barcode',
      [BarcodeFormat.qrCode, BarcodeFormat.code128],
      '1234567890128',
      BlastFeaturedContentStyle.barcode,
    ),
  ]) {
    testWidgets('$name saves the scanned value with the matching featured style', (tester) async {
      late ScannerViewModel vm;
      final router = RootStackRouter.build(
        routes: [
          NamedRouteDef(
            name: 'TestScanner',
            path: '/',
            builder: (context, data) => Builder(
              builder: (context) {
                vm = ScannerViewModel(context);
                return const Scaffold();
              },
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router.config()));
      await tester.pumpAndSettle();
      addTearDown(vm.dispose);

      for (final format in formats) {
        vm.onBarcodeDetected(BarcodeCapture(barcodes: [Barcode(rawValue: value, format: format)]));
      }
      expect(vm.scannedFormat, formats.last.name);
      vm.addThisCard('Loyalty card', 'Test User');
      await tester.pumpAndSettle();

      final document = CurrentFileService().currentFileDocument!;
      final card = BlastCard.fromJson(document.cards.single.toJson());
      expect(document.isChanged, isTrue);
      expect(card.title, 'Loyalty card');
      expect(card.rows.singleWhere((row) => row.name == 'Cardholder Name').value, 'Test User');
      expect(card.featured?.visible, isTrue);
      expect(card.featured?.style, style);
      expect(card.featured?.rows, ['Card Number']);
      expect(card.rows.singleWhere((row) => row.name == card.featured!.rows!.single).value, value);
    });
  }
}
