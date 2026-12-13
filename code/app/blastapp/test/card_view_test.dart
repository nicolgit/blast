import 'package:auto_route/auto_route.dart';
import 'package:blastapp/View/field_edit_view.dart';
import 'package:blastapp/blast_router.dart';
import 'package:blastmodel/blastattributetype.dart';
import 'package:blastmodel/blastattribute.dart';
import 'package:blastmodel/blastcard.dart';
import 'package:blastmodel/blastfeaturedcontent.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:blastapp/blastwidget/blast_featured_area.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: CardRoute.page),
        AutoRoute(page: FieldEditRoute.page),
      ];
}

void main() {
  testWidgets('featured reference follows a rename through the field editor', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'autoSave': false});
    final card = BlastCard()
      ..title = 'Featured card'
      ..rows.add(
        BlastAttribute.withParams(
          'Number',
          '123456789',
          BlastAttributeType.typeString,
        ),
      )
      ..featured = (BlastFeaturedContent()
        ..visible = true
        ..style = BlastFeaturedContentStyle.text
        ..rows = ['Number']);
    final router = _TestRouter();
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(
          deepLinkBuilder: (_) =>
              DeepLink([CardRoute(card: card, openInEditMode: true)]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final edit = find.byTooltip('edit field');
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Membership');
    await tester.enterText(find.byType(TextField).at(1), '987654321');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(card.featured!.rows, ['Membership']);
    expect(card.rows.single.value, '987654321');
    await tester.ensureVisible(find.byType(BlastFeaturedArea));
    expect(
      find.descendant(
        of: find.byType(BlastFeaturedArea),
        matching: find.text('987654321'),
      ),
      findsOneWidget,
    );
    expect(card.usedCounter, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });

  final cases = [
    ('+Password', 'password', '', BlastAttributeType.typePassword),
    ('+Title', 'title', 'title', BlastAttributeType.typeHeader),
    ('+URL', 'URL', '', BlastAttributeType.typeURL),
    ('+Value', 'attribute', '', BlastAttributeType.typeString),
  ];

  for (final (button, name, value, type) in cases) {
    testWidgets('$button opens the editor with the expected defaults',
        (tester) async {
      final card = BlastCard()..title = 'Test card';
      final router = _TestRouter();
      await tester.pumpWidget(MaterialApp.router(
        routerConfig: router.config(
          deepLinkBuilder: (_) =>
              DeepLink([CardRoute(card: card, openInEditMode: true)]),
        ),
      ));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(button));
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      final editor = tester.widget<FieldEditView>(find.byType(FieldEditView));
      expect(editor.attribute.name, name);
      expect(editor.attribute.value, value);
      expect(editor.attribute.type, type);
      expect(card.rows, isEmpty);

      router.pop(false);
      await tester.pumpAndSettle();
      expect(card.rows, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    });
  }
}
