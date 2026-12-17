import 'package:json_annotation/json_annotation.dart';

enum BlastFeaturedContentStyle {
  @JsonValue(0)
  off,
  @JsonValue(1)
  barcode,
  @JsonValue(2)
  qrcode,
  @JsonValue(3)
  text,
}
