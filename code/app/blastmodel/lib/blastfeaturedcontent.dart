import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:json_annotation/json_annotation.dart';

part 'blastfeaturedcontent.g.dart';

@JsonSerializable(fieldRename: FieldRename.pascal, explicitToJson: true)
class BlastFeaturedContent {
  bool? visible;

  @JsonKey(unknownEnumValue: BlastFeaturedContentStyle.off)
  BlastFeaturedContentStyle? style;

  List<String>? rows;

  void copyFrom(BlastFeaturedContent content) {
    visible = content.visible;
    style = content.style;
    rows = content.rows == null ? null : List.of(content.rows!);
  }

  factory BlastFeaturedContent.fromJson(Map<String, dynamic> json) =>
      _$BlastFeaturedContentFromJson(json);

  BlastFeaturedContent();

  Map<String, dynamic> toJson() => _$BlastFeaturedContentToJson(this);
}
