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
