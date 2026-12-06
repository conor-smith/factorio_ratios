part of 'data_dump.dart';

class ResourceEntityJson extends EntityJson {
  final String? category;

  ResourceEntityJson.fromJson(super.json)
    : category = json['category'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() =>
      super._toJson()..addAll({'category': category});
}
