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

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'category': category,
      'tier': tier,
      'effect': effect,
      'consumption_quality_multiplier': consumptionQualityMultiplier,
      'speed_quality_multiplier': speedQualityMultiplier,
      'productivity_quality_multiplier': productivityQualityMultiplier,
      'pollution_quality_multiplier': pollutionQualityMultiplier,
      'quality_quality_multiplier': qualityQualityMultiplier,
    });
}

class EffectReceiverJson implements JsonObject {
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

  @override
  Map<String, dynamic> toJson() => {
    'base_effect': baseEffect?.toJson(),
    'uses_module_effects': usesModuleEffects,
    'uses_beacon_effects': usesBeaconEffects,
    'uses_surface_effects': usesSurfaceEffects,
    'uses_local_effects': usesLocalEffects,
    'consumption_limits': consumptionLimits?.toJson(),
    'speed_limits': speedLimits?.toJson(),
    'productivity_limits': productivityLimits?.toJson(),
    'pollution_limits': pollutionLimits?.toJson(),
    'quality_limits': qualityLimits?.toJson(),
  };
}

class EffectJson implements JsonObject {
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

  @override
  Map<String, dynamic> toJson() => {
    'consumption': consumption,
    'speed': speed,
    'productivity': productivity,
    'pollution': pollution,
    'quality': quality,
  };
}

class EffectValueRangeJson implements JsonObject {
  final double? low;
  final double? high;

  const EffectValueRangeJson(this.low, this.high);

  EffectValueRangeJson.fromJson(Map json)
    : low = json['low']?.toDouble(),
      high = json['high']?.toDouble();

  @override
  Map<String, dynamic> toJson() => {'low': low, 'high': high};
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
