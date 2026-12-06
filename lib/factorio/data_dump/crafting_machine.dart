part of 'data_dump.dart';

class CraftingMachineJson extends EntityJson {
  final bool? qualityAffectsEnergyUsage;

  final String energyUsage;
  final double craftingSpeed;
  final List<String> craftingCategories;

  final EnergySourceJson energySource;

  final List<FluidBoxJson>? fluidBoxes;

  final EffectReceiverJson? effectReciever;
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
      craftingCategories = _deserialiseStringList(json['crafting_categories'])!,
      effectReciever = _deserialiseOrNullObject(
        json['effect_receiver'],
        EffectReceiverJson.fromJson,
      ),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      fluidBoxes = _deserialiseOrNullObjectList(
        json['fluid_boxes'],
        FluidBoxJson.fromJson,
      ),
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

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'quality_affects_energy_usage': qualityAffectsEnergyUsage,
      'energy_usage': energyUsage,
      'crafting_speed': craftingSpeed,
      'crafting_categories': craftingCategories,
      'effect_receiver': effectReciever?.toJson(),
      'energy_source': energySource.toJson(),
      'fluid_boxes': fluidBoxes
          ?.map((fluidBox) => fluidBox.toJson())
          .toList(growable: false),
      'module_slots': moduleSlots,
      'quality_affects_module_slots': qualityAffectsModuleSlots,
      'allowed_effects': allowedEffects,
      'allowed_module_categories': allowedModuleCategories,
      'crafting_speed_quality_multiplier': craftingSpeedQualityMultiplier,
      'module_slots_quality_bonus': moduleSlotsQualityBonus,
      'energy_usage_quality_multiplier': energyUsageQualityMultiplier,
    });
}

abstract class EnergySourceJson implements JsonObject {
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

  Map<String, dynamic> _toJson() => {
    'type': type,
    'emissions_per_minute': emissionsPerMinute,
  };
}

class ElectricEnergySourceJson extends EnergySourceJson {
  final String? drain;

  ElectricEnergySourceJson.fromJson(super.json)
    : drain = json['drain'],
      super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()..addAll({'drain': drain});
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

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'effectivity': effectivity,
      'burner_usage': burnerUsage,
      'fuel_categories': fuelCategories,
      'hide_from_stats': hideFromStats,
    });
}

class HeatEnergySourceJson extends EnergySourceJson {
  final String specificHeat;
  final String maxTransfer;

  HeatEnergySourceJson.fromJson(super.json)
    : specificHeat = json['specific_heat'],
      maxTransfer = json['max_transfer'],
      super._fromJson();

  @override
  Map<String, dynamic> toJson() =>
      super._toJson()
        ..addAll({'specific_heat': specificHeat, 'max_transfer': maxTransfer});
}

class FluidEnergySourceJson extends EnergySourceJson {
  final FluidBoxJson fluidBox;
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
    : fluidBox = FluidBoxJson.fromJson(json['fluid_box'] as Map),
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

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'fluid_box': fluidBox.toJson(),
      'effectivity': effectivity,
      'burns_fluid': burnsFluid,
      'scale_fluid_usage': scaleFluidUsage,
      'hide_from_stats': hideFromStats,
      'fluid_usage_per_tick': fluidUsagePerTick,
      'maximum_temperature': maximumTemperature,
      'maximum_input_temperature': maximumInputTemperature,
      'minimum_input_temperature': minimumInputTemperature,
    });
}

class VoidEnergySourceJson extends EnergySourceJson {
  VoidEnergySourceJson.fromJson(super.json) : super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson();
}

Map<String, int>? _deserialiseModuleSlotsQualityBonus(dynamic json) {
  if (json is Map) {
    return Map.unmodifiableOf(json.cast());
  } else {
    return null;
  }
}
