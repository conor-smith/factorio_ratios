part of 'models.dart';

class Surface extends PrototypeWithIcon {
  @override
  final SurfaceJson _json;

  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  Surface.fromJsonObject(super.database, SurfaceJson super.json)
    : _json = json,
      super.fromJsonObject();
}
