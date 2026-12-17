// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blastfeaturedcontent.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlastFeaturedContent _$BlastFeaturedContentFromJson(
  Map<String, dynamic> json,
) => BlastFeaturedContent()
  ..visible = json['Visible'] as bool?
  ..style = $enumDecodeNullable(
    _$BlastFeaturedContentStyleEnumMap,
    json['Style'],
    unknownValue: BlastFeaturedContentStyle.off,
  )
  ..rows = (json['Rows'] as List<dynamic>?)?.map((e) => e as String).toList();

Map<String, dynamic> _$BlastFeaturedContentToJson(
  BlastFeaturedContent instance,
) => <String, dynamic>{
  'Visible': instance.visible,
  'Style': _$BlastFeaturedContentStyleEnumMap[instance.style],
  'Rows': instance.rows,
};

const _$BlastFeaturedContentStyleEnumMap = {
  BlastFeaturedContentStyle.off: 0,
  BlastFeaturedContentStyle.barcode: 1,
  BlastFeaturedContentStyle.qrcode: 2,
  BlastFeaturedContentStyle.text: 3,
};
