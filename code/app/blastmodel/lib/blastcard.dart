import 'dart:core';
import 'package:blastmodel/blastattribute.dart';
import 'package:blastmodel/blastattributetype.dart';
import 'package:blastmodel/blastdocument.dart';
import 'package:blastmodel/blastfeaturedcontent.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:diacritic/diacritic.dart';
import 'package:uuid/uuid.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blastcard.g.dart';

@JsonSerializable(fieldRename: FieldRename.pascal, explicitToJson: true)
class BlastCard {
  BlastCard();

  String id = const Uuid().v4();

  @JsonKey(includeIfNull: true)
  String? title = "";

  @JsonKey(includeIfNull: true)
  String? notes = "";

  @JsonKey(includeIfNull: false)
  String? icon;

  bool isFavorite = false;
  late DateTime lastUpdateDateTime = DateTime.now();

  int usedCounter = 0;
  List<String> tags = List.empty(growable: true);
  List<BlastAttribute> rows = List.empty(growable: true);

  @JsonKey(includeIfNull: false)
  BlastFeaturedContent? featured;

  SearchResult seach(List<String> words, SearchOperator searchOperator, SearchWhere searchWhere) {
    // text must be lowercase AND without diacritics to work properly

    if (_searchForWordsInString(words, title, searchOperator)) {
      return SearchResult.foundInTitle;
    }

    String corpus = "";

    if (title != null) {
      corpus += "$title ";
    }

    if (searchWhere == SearchWhere.everywhere) {
      for (var tag in tags) {
        corpus += "$tag ";
      }

      if (notes != null) {
        corpus += "$notes ";
      }

      for (var row in rows) {
        switch (row.type) {
          case BlastAttributeType.typePassword:
            corpus += "${row.name} ";
            break;
          case BlastAttributeType.typeString:
          case BlastAttributeType.typeURL:
            corpus += "${row.name} ${row.value} ";
            break;
          case BlastAttributeType.typeHeader:
            corpus += "${row.name} ";
            break;
        }
      }
    }

    if (_searchForWordsInString(words, corpus, searchOperator)) {
      return searchWhere == SearchWhere.title ? SearchResult.foundInTitle : SearchResult.foundInBody;
    }

    return SearchResult.notFound;
  }

  void copyFrom(BlastCard card) {
    id = card.id;
    title = card.title;
    notes = card.notes;
    icon = card.icon;
    isFavorite = card.isFavorite;
    lastUpdateDateTime = card.lastUpdateDateTime;

    usedCounter = card.usedCounter;
    tags = List.from(card.tags);
    rows = card.rows.map((row) => BlastAttribute()..copyFrom(row)).toList();
    featured = card.featured == null
        ? null
        : (BlastFeaturedContent()..copyFrom(card.featured!));
  }

  bool _searchForWordsInString(List<String> words, String? text, SearchOperator searchOperator) {
    if (text == null) {
      return false;
    }

    text = text.toLowerCase();
    text = removeDiacritics(text);

    if (searchOperator == SearchOperator.and) {
      for (var word in words) {
        if (word.isNotEmpty) {
          if (!text.contains(word)) {
            return false;
          }
        }
      }
      return true;
    } else {
      for (var word in words) {
        if (word.isNotEmpty) {
          if (text.contains(word)) {
            return true;
          }
        }
      }
      return false;
    }
  }

  factory BlastCard.fromJson(Map<String, dynamic> json) => _$BlastCardFromJson(json);

  Map<String, dynamic> toJson() => _$BlastCardToJson(this);

  factory BlastCard.createCreditCard() {
    BlastCard card = BlastCard();
    card.title = "";
    card.tags.add("money");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Cardholder Name"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Card Number"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Expiration Date"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typePassword
      ..name = "CVV"
      ..value = "");
    card.featured = BlastFeaturedContent()
      ..visible = true
      ..style = BlastFeaturedContentStyle.text
      ..rows = ["Card Number"];
    return card;
  }

  factory BlastCard.createWebCard() {
    BlastCard card = BlastCard();
    card.title = "";
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeURL
      ..name = "URL"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Username/Email"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typePassword
      ..name = "Password"
      ..value = "");
    return card;
  }

  factory BlastCard.createFidelityCard() {
    BlastCard card = BlastCard();
    card.title = "";
    card.tags.add("personal");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Cardholder Name"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Card Number"
      ..value = "");
    card.featured = BlastFeaturedContent()
      ..visible = true
      ..style = BlastFeaturedContentStyle.barcode
      ..rows = ["Card Number"];
    return card;
  }

  factory BlastCard.createWifiCredentialsCard() {
    BlastCard card = BlastCard();
    card.title = "";
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typeString
      ..name = "Network Name (SSID)"
      ..value = "");
    card.rows.add(BlastAttribute()
      ..type = BlastAttributeType.typePassword
      ..name = "Password"
      ..value = "");
    return card;
  }
}
