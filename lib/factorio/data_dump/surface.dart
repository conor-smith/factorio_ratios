part of 'data_dump.dart';

class Surface extends PrototypeWithIcon {
  // Json fields
  final Map<String, double>? surfaceProperties;

  Surface._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.subgroupName,
    required super.icon,
    required Map<String, double>? surfaceProperties,
  }) : surfaceProperties = _unmodifiableOrNullMap(surfaceProperties),
       super._();

  Surface.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        subgroupName: json['subgroup'],
        localisedName: json['localised_name'],
        icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
        surfaceProperties: _parseStringDoubleMap(json['surface_properties']),
      );
}
