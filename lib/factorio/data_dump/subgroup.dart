part of 'data_dump.dart';

class ItemSubgroupJson extends PrototypeJson {
  final String group;

  ItemSubgroupJson._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required this.group,
  }) : super._(localisedName: null, subgroupName: null);

  ItemSubgroupJson.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        group: json['group'],
      );
}
