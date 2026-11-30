part of 'data_dump.dart';

class ModuleJson extends ItemJson {
  final String category;
  final EffectJson effect;

  final double? consumptionQualityMultiplier;
  final double? speedQualityMultiplier;
  final double? productivityQualityMultiplier;
  final double? pollutionQualityMultiplier;
  final double? qualityQualityMultiplier;

  ModuleJson.fromJson(super.json)
    : category = json['category'],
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
