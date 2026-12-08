part of 'prototypes.dart';

typedef EffectValueRange = EffectValueRangeJson;

class Module extends Item {
  @override
  final ModuleJson _json;

  // Delegated fields
  String get category => _json.category;
  int get tier => _json.tier;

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
  static final EffectValueRange _defaultRange = EffectValueRange(-0.8, 1000);
  static final EffectValueRange _defaultQuality = EffectValueRange(0, 1000);
  static EffectValueRange get _defaultConsumption => _defaultRange;
  static EffectValueRange get _defaultSpeed => _defaultRange;
  static EffectValueRange get _defaultProductivity => _defaultRange;
  static EffectValueRange get _defaultPollution => _defaultRange;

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
}

class Effect {
  final EffectJson _json;

  double get consumption => _json.consumption ?? 0;
  double get speed => _json.speed ?? 0;
  double get productivity => _json.productivity ?? 0;
  double get pollution => _json.pollution ?? 0;
  double get quality => _json.quality ?? 0;

  Effect.fromJsonObject(this._json);
}
