import 'package:barcode_widget/barcode_widget.dart';
import 'package:blastapp/ViewModel/card_viewmodel.dart';
import 'package:blastapp/blast_theme.dart';
import 'package:blastapp/blastwidget/blast_featured_area.dart';
import 'package:blastmodel/blastattribute.dart';
import 'package:blastmodel/blastattributetype.dart';
import 'package:blastmodel/blastcard.dart';
import 'package:blastmodel/blastdocument.dart';
import 'package:blastmodel/blastfeaturedcontent.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:blastmodel/currentfile_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

BlastAttribute _row(String name, String value, [BlastAttributeType type = BlastAttributeType.typeString]) =>
    BlastAttribute.withParams(name, value, type);

BlastCard _card(BlastFeaturedContentStyle style, {String value = '123456789'}) => BlastCard()
  ..title = 'Featured test'
  ..rows.add(_row('Number', value))
  ..featured = (BlastFeaturedContent()
    ..visible = true
    ..style = style
    ..rows = ['Number']);

Future<CardViewModel> _pumpCard(
  WidgetTester tester,
  BlastCard card, {
  bool editMode = false,
  double width = 400,
  bool dark = false,
}) async {
  late CardViewModel vm;
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? ThemeData.dark() : ThemeData.light(),
      home: Builder(
        builder: (context) {
          vm = CardViewModel(context, card, startInEditMode: editMode);
          return Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: ListenableBuilder(
                    listenable: vm,
                    builder: (context, _) => BlastFeaturedArea(
                      editMode: vm.editMode,
                      visible: card.featured?.visible == true,
                      style: card.featured?.style,
                      rowNames: vm.featuredRowNames,
                      selectedRow: vm.featuredRowName,
                      value: vm.featuredError == null ? vm.featuredAttribute?.value : null,
                      error: vm.featuredError,
                      onVisibleChanged: vm.updateFeaturedVisible,
                      onStyleChanged: vm.updateFeaturedStyle,
                      onRowChanged: vm.updateFeaturedRow,
                      onRendered: vm.featuredContentRendered,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(vm.dispose);
  return vm;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'autoSave': false});
    CurrentFileService().currentFileDocument = BlastDocument();
  });

  tearDown(() {
    CurrentFileService().currentFileDocument = null;
  });

  testWidgets('featured controls follow Blast light and dark foregrounds', (tester) async {
    Future<void> pumpArea(
      ThemeData theme, {
      List<String> rows = const ['Number'],
      String? selectedRow,
      String? error,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: BlastFeaturedArea(
              editMode: true,
              visible: true,
              style: BlastFeaturedContentStyle.text,
              rowNames: rows,
              selectedRow: selectedRow,
              value: 'Featured value',
              error: error,
              onVisibleChanged: (_) {},
              onStyleChanged: (_) {},
              onRowChanged: (_) {},
              onRendered: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void expectTextColor(String text, Color color) {
      final richText = tester.widget<RichText>(
        find.descendant(of: find.text(text).last, matching: find.byType(RichText)).first,
      );
      expect(richText.text.style?.color, color, reason: text);
    }

    void expectDropdownContrast(String text, Color background) {
      final label = tester.widget<Text>(find.text(text).last);
      // Menu routes must not supply a different inherited foreground.
      final foreground = label.style?.color;
      expect(foreground, isNotNull, reason: text);
      final a = foreground!.computeLuminance();
      final b = background.computeLuminance();
      final contrast = a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
      expect(contrast, greaterThanOrEqualTo(4.5), reason: text);
    }

    for (final theme in [BlastTheme.light, BlastTheme.dark, BlastTheme.light]) {
      final colors = theme.colorScheme;
      await pumpArea(theme);
      expectTextColor('Featured content', colors.onSurface);
      expectTextColor('text', colors.onSurface);
      expectDropdownContrast('text', colors.surface);
      expectTextColor('Select a field', colors.onSurfaceVariant);
      expectTextColor('Featured value', colors.onSurface);
      for (final dropdown in [
        find.byType(DropdownButton<BlastFeaturedContentStyle>),
        find.byType(DropdownButton<String>),
      ]) {
        final icon = find.descendant(of: dropdown, matching: find.byIcon(Icons.arrow_drop_down));
        expect(IconTheme.of(tester.element(icon)).color, colors.onSurfaceVariant);
      }

      await tester.tap(find.byType(DropdownButton<BlastFeaturedContentStyle>));
      await tester.pumpAndSettle();
      expectTextColor('barcode', colors.onSurface);
      expectDropdownContrast('barcode', colors.surface);
      await tester.tap(find.text('text').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      expectTextColor('Number', colors.onSurface);
      expectDropdownContrast('Number', colors.surface);
      await tester.tap(find.text('Number').last);
      await tester.pumpAndSettle();
      await pumpArea(theme, selectedRow: 'Number');
      expectTextColor('Number', colors.onSurface);
      expectDropdownContrast('Number', colors.surface);

      await pumpArea(theme, rows: [], error: 'Select a field for featured content.');
      expectTextColor('Select a field', colors.onSurfaceVariant);
      expectTextColor('Add a named text or URL field to select it.', colors.onSurface);
      expectTextColor('Select a field for featured content.', colors.onSurface);
      final disabledIcon = find.descendant(
        of: find.byType(DropdownButton<String>),
        matching: find.byIcon(Icons.arrow_drop_down),
      );
      expect(IconTheme.of(tester.element(disabledIcon)).color, colors.onSurface.withValues(alpha: .38));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('opening old cards does not create featured; activation is explicit', (tester) async {
    final card = BlastCard();
    final vm = await _pumpCard(tester, card);
    expect(tester.getSize(find.byType(BlastFeaturedArea)).height, 0);
    expect(card.featured, isNull);
    vm.toggleEditMode(true);
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(card.featured, isNull);
    expect(CurrentFileService().currentFileDocument!.isChanged, isFalse);
    await tester.tap(find.byType(SwitchListTile));
    await tester.runAsync(() => precacheImage(const AssetImage('assets/general/app-icon.png'), vm.context));
    await tester.pumpAndSettle();
    expect(card.featured!.visible, isTrue);
    expect(card.featured!.style, BlastFeaturedContentStyle.qrcode);
    expect(card.featured!.rows, isNull);
    expect(find.text('Select a field for featured content.'), findsOneWidget);
    expect(card.usedCounter, 0);
    expect(CurrentFileService().currentFileDocument!.isChanged, isTrue);
  });

  for (final style in [
    BlastFeaturedContentStyle.barcode,
    BlastFeaturedContentStyle.qrcode,
    BlastFeaturedContentStyle.text,
  ]) {
    testWidgets('${style.name} displays on open and counts once', (tester) async {
      final card = _card(style);
      final vm = await _pumpCard(tester, card, width: 240, dark: true);
      if (style == BlastFeaturedContentStyle.barcode) {
        expect(find.byType(BarcodeWidget), findsOneWidget);
      } else if (style == BlastFeaturedContentStyle.qrcode) {
        expect(find.byType(QrImageView), findsOneWidget);
        final logo = tester.widget<Image>(find.byType(Image));
        expect((logo.image as AssetImage).assetName, 'assets/general/app-icon.png');
      } else {
        expect(find.text('123456789'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      expect(card.usedCounter, 1);
      vm.refresh();
      await tester.pumpAndSettle();
      vm.toggleShowPassword(0);
      await tester.pumpAndSettle();
      expect(card.usedCounter, 1);
      expect(CurrentFileService().currentFileDocument!.isChanged, isTrue);
    });
  }

  testWidgets('edit controls preserve selection and preview while switched off', (tester) async {
    final card = _card(BlastFeaturedContentStyle.text);
    card.featured!.rows!.add('Future');
    final vm = await _pumpCard(tester, card, editMode: true);
    expect(card.usedCounter, 0);
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    vm.updateFeaturedVisible(false);
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButton<String>), findsNothing);
    expect(find.text('123456789'), findsOneWidget);
    expect(card.featured!.rows, ['Number', 'Future']);
    vm.toggleEditMode(false);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(BlastFeaturedArea)).height, 0);
    expect(card.usedCounter, 0);
    vm.toggleEditMode(true);
    vm.updateFeaturedVisible(true);
    vm.updateFeaturedStyle(BlastFeaturedContentStyle.off);
    await tester.pumpAndSettle();
    expect(find.text('123456789'), findsNothing);
    vm.toggleEditMode(false);
    await tester.pumpAndSettle();
    expect(card.usedCounter, 0);
    expect(tester.getSize(find.byType(BlastFeaturedArea)).height, 0);
  });

  testWidgets('new fidelity cards persist and display their number as a barcode',
      (tester) async {
    final card = BlastCard.createFidelityCard();
    card.rows.singleWhere((row) => row.name == 'Card Number').value =
        '1234567890123';
    final restored = BlastCard.fromJson(card.toJson());
    final vm = await _pumpCard(tester, restored);

    expect(restored.featured?.visible, isTrue);
    expect(restored.featured?.style, BlastFeaturedContentStyle.barcode);
    expect(restored.featured?.rows, ['Card Number']);
    expect(vm.featuredError, isNull);
    expect(tester.widget<BarcodeWidget>(find.byType(BarcodeWidget)).data,
        '1234567890123'.codeUnits);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nullable configuration stays hidden until manually enabled', (tester) async {
    final card = _card(BlastFeaturedContentStyle.text)..featured = BlastFeaturedContent();
    final vm = await _pumpCard(tester, card);
    expect(tester.getSize(find.byType(BlastFeaturedArea)).height, 0);
    expect(card.usedCounter, 0);
    vm.toggleEditMode(true);
    vm.updateFeaturedVisible(true);
    await tester.pumpAndSettle();
    expect(card.featured!.style, BlastFeaturedContentStyle.qrcode);
    expect(card.featured!.rows, isNull);
    vm.updateFeaturedRow('Number');
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
    expect(card.usedCounter, 0);
    vm.toggleEditMode(false);
    await tester.pumpAndSettle();
    expect(card.usedCounter, 1);
  });

  testWidgets('dropdowns change style and row while preserving later references', (tester) async {
    final card = _card(BlastFeaturedContentStyle.text);
    card.rows.addAll([
      _row('Other', 'https://example.com', BlastAttributeType.typeURL),
      _row('Other', 'duplicate'),
      _row('', 'unnamed'),
      _row('Secret', 'hidden', BlastAttributeType.typePassword),
      _row('Heading', 'title', BlastAttributeType.typeHeader),
    ]);
    card.featured!.rows!.add('Future');
    final vm = await _pumpCard(tester, card, editMode: true, width: 240);
    expect(vm.featuredRowNames, ['Number', 'Other']);
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    expect(card.featured!.rows, ['Other', 'Future']);
    expect(find.text('https://example.com'), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<BlastFeaturedContentStyle>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('qrcode').last);
    await tester.pumpAndSettle();
    expect(card.featured!.style, BlastFeaturedContentStyle.qrcode);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('duplicate resolution follows card order, rename and deletion', (tester) async {
    final card = _card(BlastFeaturedContentStyle.text);
    final first = card.rows.first;
    final second = _row('Number', 'second');
    card.rows.add(second);
    card.featured!.rows!.add('Future');
    final vm = await _pumpCard(tester, card, editMode: true);
    expect(vm.featuredAttribute, same(first));
    vm.reorderAttributes(1, 0);
    await tester.pumpAndSettle();
    expect(vm.featuredAttribute, same(second));
    expect(find.text('second'), findsOneWidget);
    vm.updateAttributeName(second, 'Renamed');
    await tester.pumpAndSettle();
    expect(card.featured!.rows, ['Renamed', 'Future']);
    vm.updateAttributeValue(second, 'changed');
    await tester.pumpAndSettle();
    expect(find.text('changed'), findsOneWidget);
    vm.updateAttributeName(first, 'Renamed');
    vm.deleteAttribute(second);
    await tester.pumpAndSettle();
    expect(card.featured!.rows, ['', 'Future']);
    expect(vm.featuredAttribute, isNull);
    expect(find.text('Select a field for featured content.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  final invalidCases = [
    ('missing', 'The featured field no longer exists.'),
    ('empty', 'The featured field is empty.'),
    ('password', 'Only text and URL fields can be featured.'),
    ('header', 'Only text and URL fields can be featured.'),
    ('barcode', 'This field cannot be encoded as a Code 128 barcode.'),
    ('qrcode', 'This field cannot be encoded as a QR code.'),
  ];
  for (final (kind, message) in invalidCases) {
    testWidgets('$kind shows a message without counting or alternate content', (tester) async {
      final card = _card(
        kind == 'barcode'
            ? BlastFeaturedContentStyle.barcode
            : kind == 'qrcode'
            ? BlastFeaturedContentStyle.qrcode
            : BlastFeaturedContentStyle.text,
      );
      switch (kind) {
        case 'missing':
          card.rows.clear();
        case 'empty':
          card.rows.first.value = '';
        case 'password':
          card.rows.first.type = BlastAttributeType.typePassword;
          card.rows.add(_row('Number', 'alternate'));
        case 'header':
          card.rows.first.type = BlastAttributeType.typeHeader;
        case 'barcode':
          card.rows.first.value = '\u{1f600}';
        case 'qrcode':
          card.rows.first.value = 'a' * 4000;
      }
      final vm = await _pumpCard(tester, card);
      expect(find.text(message), findsOneWidget);
      expect(find.text('alternate'), findsNothing);
      expect(card.usedCounter, 0);
      vm.refresh();
      await tester.pumpAndSettle();
      expect(card.usedCounter, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('usage already counted by a field is not counted again', (tester) async {
    final card = _card(BlastFeaturedContentStyle.text);
    final vm = await _pumpCard(tester, card, editMode: true);
    vm.toggleShowPassword(0);
    await tester.pumpAndSettle();
    expect(card.usedCounter, 1);
    vm.toggleEditMode(false);
    await tester.pumpAndSettle();
    expect(find.text('123456789'), findsOneWidget);
    expect(card.usedCounter, 1);
  });
}
