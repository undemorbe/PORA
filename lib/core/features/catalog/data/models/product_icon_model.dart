import 'package:json_annotation/json_annotation.dart';

part 'product_icon_model.g.dart';

@JsonSerializable(createToJson: false)
class ProductIconModel {
  const ProductIconModel({required this.icon, this.section});

  factory ProductIconModel.fromJson(Map<String, dynamic> json) =>
      _$ProductIconModelFromJson(json);

  /// Имя картинки, как в `ProductKind.art`.
  final String icon;

  /// Раздел магазина; старый сервер его не присылает.
  final String? section;
}
