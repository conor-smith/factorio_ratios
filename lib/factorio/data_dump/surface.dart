part of 'data_dump.dart';

class SurfaceJson extends PrototypeWithIconJson {
  final Map<String, double>? surfaceProperties;

  SurfaceJson.fromJson(super.json)
    : surfaceProperties = _deserialiseStringToDoubleMap(
        json['surface_properties'],
      ),
      super.fromJson();

  @override
  Map<String, dynamic> toJson() =>
      super._toJson()..addAll({'surface_properties': surfaceProperties});
}

class PlanetJson extends PrototypeWithIconJson {
  final bool? entitiesRequireHeating;
  final String? pollutantType;
  final Map<String, double>? surfaceProperties;

  PlanetJson.fromJson(super.json)
    : entitiesRequireHeating = json['entities_require_heating'],
      pollutantType = json['pollutant_type'],
      surfaceProperties = _deserialiseStringToDoubleMap(
        json['surface_properties'],
      ),
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'entities_require_heating': entitiesRequireHeating,
      'pollutant_type': pollutantType,
      'surface_properties': surfaceProperties,
    });
}
