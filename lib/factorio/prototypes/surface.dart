part of 'prototypes.dart';

abstract class Surface implements PrototypeWithIcon {
  bool get entitiesRequireHeating;
  String? get pollutantType;
  Map<String, double> get surfaceProperties;

  Set<Recipe> get allowedRecipes;
  ComplexRelationship<Set<Recipe>> get _allowedRecipes;

  factory Surface.fromJsonObject(
    Database database,
    PrototypeWithIconJson json,
  ) => switch (json.type) {
    'surface' => SurfaceImpl.fromJsonObject(database, json as SurfaceJson),
    _ => PlanetSurface.fromJsonObject(database, json as PlanetJson),
  };
}

class SurfaceImpl extends PrototypeWithIcon implements Surface {
  @override
  final SurfaceJson _json;

  // Delegated fields
  @override
  bool get entitiesRequireHeating => false;
  @override
  String? get pollutantType => null;
  @override
  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  // Late fields
  @override
  Set<Recipe> get allowedRecipes => _allowedRecipes.value;

  SurfaceImpl.fromJsonObject(super.database, SurfaceJson super.json)
    : _json = json,
      super.fromJsonObject();

  @override
  late final ComplexRelationship<Set<Recipe>> _allowedRecipes =
      ComplexRelationship(_database._resolveRecipeToSurface);

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_allowedRecipes]);
}

class PlanetSurface extends PrototypeWithIcon implements Surface {
  @override
  final PlanetJson _json;

  // Delegated fields
  @override
  bool get entitiesRequireHeating => _json.entitiesRequireHeating ?? false;
  @override
  String? get pollutantType => _json.pollutantType;
  @override
  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  // Late fields
  @override
  Set<Recipe> get allowedRecipes => _allowedRecipes.value;

  PlanetSurface.fromJsonObject(super.database, PlanetJson super.json)
    : _json = json,
      super.fromJsonObject();

  @override
  late final ComplexRelationship<Set<Recipe>> _allowedRecipes =
      ComplexRelationship(_database._resolveRecipeToSurface);

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_allowedRecipes]);
}
