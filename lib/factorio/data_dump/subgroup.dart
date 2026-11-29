part of 'data_dump.dart';

class ItemSubgroup extends Prototype {
  // Json fields
  final String group;

  ItemSubgroup._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required this.group,
  }) : super._(localisedName: null, subgroupName: null);

  ItemSubgroup.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        group: json['group'],
      );
}
