part of 'prototypes.dart';

class Technology extends PrototypeWithIcon {
  @override
  final TechnologyJson _json;

  // Delegated fields
  bool get enabled => _json.enabled ?? true;

  // Calculated fields
  final List<Modifier> effects;

  Technology.fromObjectJson(TechnologyJson super.json)
    : _json = json,
      effects = List.unmodifiableOf(
        (json.effects ?? const []).map(
          (mJson) => Modifier.fromJsonObject(mJson),
        ),
      ),
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.technology);

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    for (var effect in effects) {
      effect._buildRelationships(database);
    }
  }
}

abstract class Modifier {
  ModifierJson get _json;

  // Delegated fields
  String get type => _json.type;

  const Modifier();

  factory Modifier.fromJsonObject(ModifierJson json) => switch (json.type) {
    'unlock-recipe' => UnlockRecipeModifier.fromJsonObject(
      json as UnlockRecipeModifierJson,
    ),
    _ => _ModifierImpl.fromJsonObject(json),
  };

  void _buildRelationships(Database database) {}
}

class _ModifierImpl extends Modifier {
  @override
  final ModifierJson _json;

  _ModifierImpl.fromJsonObject(this._json);
}

class UnlockRecipeModifier extends Modifier {
  @override
  final UnlockRecipeModifierJson _json;

  // Late fields
  Recipe get recipe => _recipe;

  late final Recipe _recipe;

  UnlockRecipeModifier.fromJsonObject(this._json);

  @override
  void _buildRelationships(Database database) =>
      _recipe = database.recipes[_json.recipe]!;
}
