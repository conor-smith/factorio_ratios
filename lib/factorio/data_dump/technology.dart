part of 'data_dump.dart';

class TechnologyJson extends PrototypeWithIconJson {
  final bool? enabled;
  final List<ModifierJson>? effects;

  TechnologyJson.fromJson(super.json)
    : enabled = json['enabled'],
      effects = _deserialiseOrNullObjectList(
        json['effects'],
        ModifierJson.fromJson,
      ),
      super.fromJson();
}

class ModifierJson {
  final String type;

  ModifierJson._fromJson(Map json) : type = json['type'];

  factory ModifierJson.fromJson(Map json) => switch (json['type']) {
    'unlock-recipe' => UnlockeRecipeModifierJson.fromJson(json),
    _ => ModifierJson._fromJson(json),
  };
}

class UnlockeRecipeModifierJson extends ModifierJson {
  final String recipe;

  UnlockeRecipeModifierJson.fromJson(super.json)
    : recipe = json['recipe'],
      super._fromJson();
}
