part of 'prototypes.dart';

class Surface extends PrototypeWithIcon {
  @override
  final SurfaceJson _json;

  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  Surface.fromJsonObject(SurfaceJson super.json)
    : _json = json,
      super.fromJsonObject();
}
