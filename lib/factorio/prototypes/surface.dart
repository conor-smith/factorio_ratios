part of 'prototypes.dart';

class Surface extends PrototypeWithIcon {
  @override
  final SurfaceJson _json;

  // Delegated fields
  Map<String, double> get surfaceProperties =>
      _json.surfaceProperties ?? const {};

  // Late fields
  Set<Recipe> get allowedRecipes => _allowedRecipes;

  late final Set<Recipe> _allowedRecipes;

  Surface.fromJsonObject(SurfaceJson super.json)
    : _json = json,
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    _allowedRecipes = surfaceProperties.isEmpty
        ? Set.unmodifiable(database.recipes.values)
        : Set.unmodifiable(
            database.recipes.values.where(
              (recipe) =>
                  recipe.surfaceConditions == null ||
                  recipe.surfaceConditions!.every((condition) {
                    var property = surfaceProperties[condition.property];

                    return property != null &&
                        property >= condition.min &&
                        property <= condition.max;
                  }),
            ),
          );
  }
}
