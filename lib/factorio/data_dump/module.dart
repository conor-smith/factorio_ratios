part of 'data_dump.dart';

class ModuleJson extends ItemJson {
  final String category;
  final int tier;
  final EffectJson effect;

  final double? consumptionQualityMultiplier;
  final double? speedQualityMultiplier;
  final double? productivityQualityMultiplier;
  final double? pollutionQualityMultiplier;
  final double? qualityQualityMultiplier;

  ModuleJson.fromJson(super.json)
    : category = json['category'],
      tier = json['tier'],
      effect = EffectJson.fromJson(json['effect'] as Map),
      consumptionQualityMultiplier = json['consumption_quality_multiplier']
          ?.toDouble(),
      speedQualityMultiplier = json['speed_quality_multiplier']?.toDouble(),
      productivityQualityMultiplier = json['productivity_quality_multiplier']
          ?.toDouble(),
      pollutionQualityMultiplier = json['pollution_quality_multiplier']
          ?.toDouble(),
      qualityQualityMultiplier = json['quality_quality_multiplier']?.toDouble(),
      super._fromJson();
}

class EffectReceiverJson {
  final EffectJson? baseEffect;

  final bool? usesModuleEffects;
  final bool? usesBeaconEffects;
  final bool? usesSurfaceEffects;
  final bool? usesLocalEffects;

  final EffectValueRangeJson? consumptionLimits;
  final EffectValueRangeJson? speedLimits;
  final EffectValueRangeJson? productivityLimits;
  final EffectValueRangeJson? pollutionLimits;
  final EffectValueRangeJson? qualityLimits;

  EffectReceiverJson.fromJson(Map json)
    : baseEffect = _deserialiseOrNullObject(
        json['base_effect'],
        EffectJson.fromJson,
      ),
      usesModuleEffects = json['uses_module_effects'],
      usesBeaconEffects = json['uses_beacon_effects'],
      usesSurfaceEffects = json['uses_surface_effects'],
      usesLocalEffects = json['uses_local_effects'],
      consumptionLimits = _deserialiseOrNullObject(
        json['consumption_limits'],
        EffectValueRangeJson.fromJson,
      ),
      speedLimits = _deserialiseOrNullObject(
        json['speed_limits'],
        EffectValueRangeJson.fromJson,
      ),
      productivityLimits = _deserialiseOrNullObject(
        json['productivity_limits'],
        EffectValueRangeJson.fromJson,
      ),
      pollutionLimits = _deserialiseOrNullObject(
        json['pollution_limits'],
        EffectValueRangeJson.fromJson,
      ),
      qualityLimits = _deserialiseOrNullObject(
        json['quality_limits'],
        EffectValueRangeJson.fromJson,
      );
}

class EffectJson {
  final double? consumption;
  final double? speed;
  final double? productivity;
  final double? pollution;
  final double? quality;

  EffectJson.fromJson(Map json)
    : consumption = json['consumption']?.toDouble(),
      speed = json['speed']?.toDouble(),
      productivity = json['productivity']?.toDouble(),
      pollution = json['pollution']?.toDouble(),
      quality = json['quality']?.toDouble();
}

class EffectValueRangeJson {
  final double? low;
  final double? high;

  EffectValueRangeJson(this.low, this.high);

  EffectValueRangeJson.fromJson(Map json)
    : low = json['low']?.toDouble(),
      high = json['high']?.toDouble();
}

List<String>? _deserialiseAllowedEffects(dynamic json) {
  if (json is String) {
    return List.unmodifiableOf([json]);
  } else if (json is List) {
    return List.unmodifiableOf(json.cast());
  } else {
    return null;
  }
}
