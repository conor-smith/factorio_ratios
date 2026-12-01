part of 'models.dart';

class Technology extends PrototypeWithIcon {
  @override
  final TechnologyJson _json;

  // Delegated fields
  bool get enabled => _json.enabled ?? true;

  // Calculated fields
  final List<Modifier> effects;

  Technology.fromObjectJson(super.database, TechnologyJson super.json)
    : _json = json,
      effects = List.unmodifiableOf(
        (json.effects ?? const []).map(
          (mJson) => Modifier.fromJsonObject(database, mJson),
        ),
      ),
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.technology);
}

abstract class Modifier {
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
  late final Recipe recipe;

  UnlockRecipeModifier.fromJsonObject(this._database, this._json);
}
