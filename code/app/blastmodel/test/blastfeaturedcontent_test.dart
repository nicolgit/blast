import 'dart:convert';

import 'package:blastmodel/blastcard.dart';
import 'package:blastmodel/blastdocument.dart';
import 'package:blastmodel/blastfeaturedcontent.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new credit cards feature the card number as text and persist it', () {
    final card = BlastCard.createCreditCard();
    final number = card.rows.singleWhere((row) => row.name == 'Card Number');
    number.value = '4111111111111111';

    final restored = BlastCard.fromJson(jsonDecode(jsonEncode(card.toJson())));
    expect(restored.featured?.visible, isTrue);
    expect(restored.featured?.style, BlastFeaturedContentStyle.text);
    expect(restored.featured?.rows, ['Card Number']);
    expect(
      restored.rows
          .singleWhere((row) => row.name == restored.featured!.rows!.single)
          .value,
      number.value,
    );
  });

  test('old cards and explicit null remain unconfigured', () {
    final json = BlastCard().toJson();
    expect(json.containsKey('Featured'), isFalse);
    expect(BlastCard.fromJson(json).featured, isNull);
    expect(BlastCard.fromJson({...json, 'Featured': null}).featured, isNull);
    final content = BlastFeaturedContent.fromJson({});
    expect(content.visible, isNull);
    expect(content.style, isNull);
    expect(content.rows, isNull);
  });

  test('all styles persist as explicit numeric values through a document', () {
    for (final (index, style) in BlastFeaturedContentStyle.values.indexed) {
      final card = BlastCard()
        ..featured = (BlastFeaturedContent()
          ..visible = true
          ..style = style
          ..rows = ['Card Number', 'Future reference']);
      expect(card.toJson()['Featured']['Style'], index);
      final document = BlastDocument()..cards.add(card);
      final restored = BlastDocument.fromJson(jsonDecode(document.toString()));
      final featured = restored.cards.single.featured!;
      expect(featured.visible, isTrue);
      expect(featured.style, style);
      expect(featured.rows, ['Card Number', 'Future reference']);
    }
  });

  test(
    'unknown styles are off, null stays null, malformed rows are rejected',
    () {
      expect(
        BlastFeaturedContent.fromJson({'Style': 99}).style,
        BlastFeaturedContentStyle.off,
      );
      expect(BlastFeaturedContent.fromJson({'Style': null}).style, isNull);
      expect(
        () => BlastFeaturedContent.fromJson({
          'Rows': [42],
        }),
        throwsA(isA<TypeError>()),
      );
    },
  );

  test('copyFrom deep copies featured and clears an absent source', () {
    final source = BlastCard()
      ..featured = (BlastFeaturedContent()
        ..visible = true
        ..style = BlastFeaturedContentStyle.qrcode
        ..rows = ['Number']);
    final copy = BlastCard()..copyFrom(source);
    copy.featured!.rows![0] = 'Other';
    copy.featured!.visible = false;
    expect(source.featured!.rows, ['Number']);
    expect(source.featured!.visible, isTrue);
    copy.copyFrom(BlastCard());
    expect(copy.featured, isNull);
  });
}
