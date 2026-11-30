part of 'data_dump.dart';

class CraftingMachineJson extends EntityJson {
  final bool? qualityAffectsEnergyUsage;

  final String energyUsage;
  final double craftingSpeed;
  final List<String>? craftingCategories;

  final EnergySourceJson energySource;

  final int? moduleSlots;
  final bool? qualityAffectsModuleSlots;

  final List<String>? allowedEffects;
  final List<String>? allowedModuleCategories;

  final Map<String, double>? craftingSpeedQualityMultiplier;
  final Map<String, int>? moduleSlotsQualityBonus;
  final Map<String, double>? energyUsageQualityMultiplier;

  CraftingMachineJson.fromJson(super.json)
    : qualityAffectsEnergyUsage = json['quality_affects_energy_usage'],
      energyUsage = json['energy_usage'],
      craftingSpeed = json['crafting_speed'].toDouble(),
      craftingCategories = _deserialiseStringList(json['crafting_categories']),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      moduleSlots = json['module_slots'],
      qualityAffectsModuleSlots = json['quality_affects_module_slots'],
      allowedEffects = _deserialiseAllowedEffects(json['allowed_effects']),
      allowedModuleCategories = _deserialiseStringList(
        json['allowed_module_categories'],
      ),
      craftingSpeedQualityMultiplier = _deserialiseStringToDoubleMap(
        json['crafting_speed_quality_multiplier'],
      ),
      moduleSlotsQualityBonus = _deserialiseModuleSlotsQualityBonus(
        json['module_slots_quality_bonus'],
      ),
      energyUsageQualityMultiplier = _deserialiseStringToDoubleMap(
        json['energy_usage_quality_multiplier'],
      ),
      super.fromJson();
}

abstract class EnergySourceJson {
  final String type;

  final Map<String, double>? emissionsPerMinute;

  EnergySourceJson._fromJson(Map json)
    : type = json['type'],
      emissionsPerMinute = _deserialiseStringToDoubleMap(
        json['emissions_per_minute'],
      );

  factory EnergySourceJson.fromJson(Map json) => switch (json['type']) {
    'electric' => ElectricEnergySourceJson.fromJson(json),
    'burner' => BurnerEnergySourceJson.fromJson(json),
    'heat' => HeatEnergySourceJson.fromJson(json),
    'fluid' => FluidEnergySourceJson.fromJson(json),
    _ => VoidEnergySourceJson.fromJson(json),
  };
}

class ElectricEnergySourceJson extends EnergySourceJson {
  final String? drain;

  ElectricEnergySourceJson.fromJson(super.json)
    : drain = json['drain'],
      super._fromJson();
}

class BurnerEnergySourceJson extends EnergySourceJson {
  final double? effectivity;
  final String? burnerUsage;
  final List<String>? fuelCategories;
  final bool? hideFromStats;

  BurnerEnergySourceJson.fromJson(super.json)
    : effectivity = json['effectivity']?.toDouble(),
      burnerUsage = json['burner_usage'],
      fuelCategories = _deserialiseStringList(json['fuel_categories']),
      hideFromStats = json['hide_from_stats'],
      super._fromJson();
}

class HeatEnergySourceJson extends EnergySourceJson {
  final String specificHeat;
  final String maxTransfer;

  HeatEnergySourceJson.fromJson(super.json)
    : specificHeat = json['specific_heat'],
      maxTransfer = json['max_transfer'],
      super._fromJson();
}

class FluidEnergySourceJson extends EnergySourceJson {
  final String? filter;
  final double? effectivity;
  final bool? burnsFluid;
  final bool? scaleFluidUsage;
  final bool? hideFromStats;
  final double? fluidUsagePerTick;
  final double? maximumTemperature;
  final double? minimumInputTemperature;
  final double? maximumInputTemperature;
  final SpentFluidSpecificationJson? spentFluid;

  FluidEnergySourceJson.fromJson(super.json)
    : filter = json['fluid_box']['filter'],
      effectivity = json['effectivity']?.toDouble(),
      burnsFluid = json['burns_fluid'],
      scaleFluidUsage = json['scale_fluid_usage'],
      hideFromStats = json['hide_from_stats'],
      fluidUsagePerTick = json['fluid_usage_per_tick']?.toDouble(),
      maximumTemperature = json['maximum_temperature']?.toDouble(),
      minimumInputTemperature = json['minimum_input_temperature']?.toDouble(),
      maximumInputTemperature = json['maximum_input_temperature']?.toDouble(),
      spentFluid = _deserialiseOrNullObject(
        json['spent_fluid'],
        SpentFluidSpecificationJson.fromJson,
      ),
      super._fromJson();
}

class VoidEnergySourceJson extends EnergySourceJson {
  VoidEnergySourceJson.fromJson(super.json) : super._fromJson();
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
  final double? hight;

  EffectValueRangeJson.fromJson(Map json)
    : low = json['low']?.toDouble(),
      hight = json['high']?.toDouble();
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

Map<String, int>? _deserialiseModuleSlotsQualityBonus(dynamic json) {
  if (json is Map) {
    return Map.unmodifiableOf(json.cast());
  } else {
    return null;
  }
}
