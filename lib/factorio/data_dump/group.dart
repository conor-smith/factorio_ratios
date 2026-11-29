part of 'data_dump.dart';

class ItemGroupJson extends PrototypeWithIconJson {
  ItemGroupJson._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.icon,
  }) : super._(subgroupName: null);

  ItemGroupJson.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        localisedName: json['localised_name'],
        icon: Icon.fromTopLevelJson(json, ExpectedIconSize.itemGroup),
      );
}
