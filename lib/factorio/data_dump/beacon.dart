part of 'data_dump.dart';

class BeaconJson extends EntityJson {
  final String energyUsage;
  final EnergySourceJson energySource;

  final double distributionEffectivity;
  final double? distributionEffectivityBonusPerQualityLevel;

  final int moduleSlots;
  final bool? qualityAffectsModuleSlots;

  final List<String>? allowedEffects;
  final List<String>? allowedModuleCategories;

  final List<double>? profile;
  final String? beaconCounter;

  BeaconJson.fromJson(super.json)
    : energyUsage = json['energy_usage'],
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      distributionEffectivity = json['distribution_effectivity'].toDouble(),
      distributionEffectivityBonusPerQualityLevel =
          json['distribution_effectivity_bonus_per_quality_level']?.toDouble(),
      moduleSlots = json['module_slots'],
      qualityAffectsModuleSlots = json['quality_affects_module_slots'],
      allowedEffects = _deserialiseAllowedEffects(json['allowed_effects']),
      allowedModuleCategories = _deserialiseStringList(
        json['allowed_module_categories'],
      ),
      profile = _deserialiseProfile(json['profile']),
      beaconCounter = json['beacon_counter']?.toDouble(),
      super.fromJson();
}

List<double>? _deserialiseProfile(dynamic json) {
  if (json is List) {
    return List.unmodifiableOf(json.map((number) => number.toDouble()));
  } else {
    return null;
  }
}
