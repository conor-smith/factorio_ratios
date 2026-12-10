part of 'prototypes.dart';

class Surface extends PrototypeWithIcon {
  @override
  final SurfaceJson _json;

  // Delegated fields
  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  // Late fields
  Set<Recipe> get allowedRecipes => _allowedRecipes.value;

  Surface.fromJsonObject(super.database, SurfaceJson super.json)
    : _json = json,
      super.fromJsonObject();

  late final ComplexRelationship<Set<Recipe>> _allowedRecipes =
      ComplexRelationship(_database._resolveRecipeToSurface);

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_allowedRecipes]);
}
