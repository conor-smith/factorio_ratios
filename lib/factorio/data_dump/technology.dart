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

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'enabled': enabled,
      'effects': effects
          ?.map((modifier) => modifier.toJson())
          .toList(growable: false),
    });
}

class ModifierJson implements JsonObject {
  final String type;

  ModifierJson._fromJson(Map json) : type = json['type'];

  factory ModifierJson.fromJson(Map json) => switch (json['type']) {
    'unlock-recipe' => UnlockRecipeModifierJson.fromJson(json),
    _ => ModifierJson._fromJson(json),
  };

  Map<String, dynamic> _toJson() => {'type': type};

  @override
  Map<String, dynamic> toJson() => _toJson();
}

class UnlockRecipeModifierJson extends ModifierJson {
  final String recipe;

  UnlockRecipeModifierJson.fromJson(super.json)
    : recipe = json['recipe'],
      super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()..addAll({'recipe': recipe});
}
