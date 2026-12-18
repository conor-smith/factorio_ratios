part of 'prototypes.dart';

typedef EffectValueRange = EffectValueRangeJson;

class Module extends Item {
  @override
  final ModuleJson _json;

  // Delegated fields
  String get category => _json.category;
  int get tier => _json.tier;

  // TODO - Figure out what these actually do
  double get consumptionQualityMultiplier =>
      _json.consumptionQualityMultiplier ?? (effect.consumption < 0 ? 1 : 0);
  double? get speedQualityMultiplier =>
      _json.speedQualityMultiplier ?? (effect.speed > 0 ? 1 : 0);
  double? get productivityQualityMultiplier =>
      _json.productivityQualityMultiplier ?? (effect.productivity > 0 ? 1 : 0);
  double? get pollutionQualityMultiplier =>
      _json.pollutionQualityMultiplier ?? (effect.pollution < 0 ? 1 : 0);
  double? get qualityQualityMultiplier =>
      _json.qualityQualityMultiplier ?? (effect.quality > 0 ? 1 : 0);

  // Calculated fields
  final Effect effect;

  Module.fromJsonObject(super.database, ModuleJson super.json)
    : _json = json,
      effect = Effect.fromJsonObject(json.effect),
      super._fromJsonObject();
}

class EffectReceiver {
  static const EffectValueRange _defaultRange = EffectValueRange(-0.8, 1000);

  static EffectValueRange get _defaultConsumption => _defaultRange;
  static EffectValueRange get _defaultSpeed => _defaultRange;
  static EffectValueRange get _defaultProductivity => _defaultRange;
  static EffectValueRange get _defaultPollution => _defaultRange;
  static const EffectValueRange _defaultQuality = EffectValueRange(0, 1000);

  final EffectReceiverJson _json;

  // Delegated fields
  bool get usesModuleEffects => _json.usesModuleEffects ?? true;
  bool get usesBeaconEffects => _json.usesBeaconEffects ?? true;
  bool get usesSurfaceEffects => _json.usesSurfaceEffects ?? true;
  bool get usesLocalEffects => _json.usesLocalEffects ?? true;

  EffectValueRange get consumptionLimits =>
      _json.consumptionLimits ?? _defaultConsumption;
  EffectValueRange get speedLimits => _json.speedLimits ?? _defaultSpeed;
  EffectValueRange get productivityLimits =>
      _json.productivityLimits ?? _defaultProductivity;
  EffectValueRange get pollutionLimits =>
      _json.pollutionLimits ?? _defaultPollution;
  EffectValueRange get qualityLimits => _json.qualityLimits ?? _defaultQuality;

  // Calculated fields
  final Effect? baseEffect;

  EffectReceiver.fromJsonObject(this._json)
    : baseEffect = _json.baseEffect != null
          ? Effect.fromJsonObject(_json.baseEffect!)
          : null;

  EffectValueRange getRange(EffectType effectType) => switch (effectType) {
    EffectType.consumption => consumptionLimits,
    EffectType.speed => speedLimits,
    EffectType.productivity => productivityLimits,
    EffectType.pollution => pollutionLimits,
    EffectType.quality => qualityLimits,
  };
}

class Effect {
  final double consumption;
  final double speed;
  final double productivity;
  final double pollution;
  final double quality;

  Effect({
    this.consumption = 0,
    this.speed = 0,
    this.productivity = 0,
    this.pollution = 0,
    this.quality = 0,
  });

  Effect.fromJsonObject(EffectJson json)
    : this(
        consumption: json.consumption ?? 0,
        speed: json.speed ?? 0,
        productivity: json.productivity ?? 0,
        pollution: json.pollution ?? 0,
        quality: json.quality ?? 0,
      );

  double operator [](EffectType type) => switch (type) {
    EffectType.consumption => consumption,
    EffectType.speed => speed,
    EffectType.productivity => productivity,
    EffectType.pollution => pollution,
    EffectType.quality => quality,
  };
}
