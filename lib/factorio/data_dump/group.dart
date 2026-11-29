part of 'data_dump.dart';

class ItemGroup extends PrototypeWithIcon {
  ItemGroup._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.icon,
  }) : super._(jsonSubgroup: null);

  ItemGroup.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        localisedName: json['localised_name'],
        icon: Icon.fromTopLevelJson(json, ExpectedIconSize.itemGroup),
      );

  @override
  ItemSubgroup? _getSubgroup() => null;
}
