part of 'data_dump.dart';

class ItemSubgroupJson extends PrototypeJson {
  final String group;

  ItemSubgroupJson.fromJson(super.json)
    : group = json['group'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()..addAll({'group': group});
}
