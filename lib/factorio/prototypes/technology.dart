part of 'prototypes.dart';

class Technology extends PrototypeWithIcon {
  @override
  final TechnologyJson _json;

  // Delegated fields
  bool get enabled => _json.enabled ?? true;

  // Calculated fields
  final List<Modifier> effects;

  Technology.fromJsonObject(super.database, TechnologyJson super.json)
    : _json = json,
      effects = List.unmodifiableOf(
        (json.effects ?? const []).map(
          (mJson) => Modifier.fromJsonObject(database, mJson),
        ),
      ),
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.technology);

  @override
  Iterable<Relationship> getRelationships() => super
      .getRelationships()
      .followedBy(effects.expand((modifier) => modifier.getRelationships()));
}

abstract class Modifier implements HasRelationships {
  ModifierJson get _json;

  // Delegated fields
  String get type => _json.type;

  const Modifier();

  factory Modifier.fromJsonObject(Database database, ModifierJson json) =>
      switch (json.type) {
        'unlock-recipe' => UnlockRecipeModifier.fromJsonObject(
          database,
          json as UnlockRecipeModifierJson,
        ),
        _ => _ModifierImpl.fromJsonObject(json),
      };

  @override
  Iterable<Relationship> getRelationships() => const [];
}

class _ModifierImpl extends Modifier {
  @override
  final ModifierJson _json;

  _ModifierImpl.fromJsonObject(this._json);
}

class UnlockRecipeModifier extends Modifier {
  final Database _database;
  @override
  final UnlockRecipeModifierJson _json;

  // Late fields
  Recipe get recipe => _recipe.value;

  late final SimpleRelationship<Recipe> _recipe = SimpleRelationship(
    () => _database.recipes[_json.recipe]!,
  );

  UnlockRecipeModifier.fromJsonObject(this._database, this._json);

  @override
  Iterable<Relationship> getRelationships() => [_recipe];
}
