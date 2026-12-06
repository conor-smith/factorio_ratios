part of 'data_dump.dart';

class QualityJson extends PrototypeWithIconJson {
  final bool? drawSpriteByDefault;

  final int level;

  final String? next;
  final double? nextProbability;
  final double? chainProbability;
  final double? previousProbability;
  final double? previousChainProbability;

  final double? beaconPowerUsageMultiplier;
  final double? sciencePackDrainMultiplier;
  final double? defaultMultiplier;
  final double? inserterSpeedMultiplier;
  final double? fluidWagonCapacityMultiplier;
  final double? cargoWagonInventorySizeMultiplier;
  final double? labResearchSpeedMultiplier;
  final double? craftingMachineSpeedMultiplier;
  final double? craftingMachineEnergyUsageMutliplier;
  final double? toolDurabilityMultiplier;
  final double? scienceCapacityMultiplier;

  final double? moduleConsumptionMultiplier;
  final double? moduleSpeedMultiplier;
  final double? moduleProductivityMultiplier;
  final double? modulePollutionMultiplier;
  final double? moduleQualityMultiplier;

  final double? spoilTicksMultiplier;

  final int? beaconModuleSlotsBonus;
  final int? craftingMachineModuleSlotsBonus;
  final int? miningDrillModuleSlotsBonus;
  final int? labModuleSlotsBonus;

  QualityJson.fromJson(super.json)
    : drawSpriteByDefault = json['draw_sprite_by_default'],
      level = json['level'],
      next = json['next'],
      nextProbability = json['next_probability']?.toDouble(),
      chainProbability = json['chain_probability']?.toDouble(),
      previousProbability = json['previous_probability']?.toDouble(),
      previousChainProbability = json['previous_chain_probability']?.toDouble(),
      beaconPowerUsageMultiplier = json['beacon_power_usage_multiplier']
          ?.toDouble(),
      sciencePackDrainMultiplier = json['science_pack_drain_multiplier']
          ?.toDouble(),
      defaultMultiplier = json['default_multiplier']?.toDouble(),
      inserterSpeedMultiplier = json['inserter_speed_multiplier']?.toDouble(),
      fluidWagonCapacityMultiplier = json['fluid_wagon_capacity_mutliplier']
          ?.toDouble(),
      cargoWagonInventorySizeMultiplier =
          json['cargo_wagon_inventory_size_multiplier']?.toDouble(),
      labResearchSpeedMultiplier = json['lab_research_speed_multiplier']
          ?.toDouble(),
      craftingMachineSpeedMultiplier = json['crafting_machine_speed_multiplier']
          ?.toDouble(),
      craftingMachineEnergyUsageMutliplier =
          json['crafting_machine_energy_usage_multiplier']?.toDouble(),
      toolDurabilityMultiplier = json['tool_durability_multiplier']?.toDouble(),
      scienceCapacityMultiplier = json['science_capacity_multiplier']
          ?.toDouble(),
      moduleConsumptionMultiplier = json['module_consumption_multiplier']
          ?.toDouble(),
      moduleSpeedMultiplier = json['module_speed_multiplier']?.toDouble(),
      moduleProductivityMultiplier = json['module_productivity_multiplier']
          ?.toDouble(),
      modulePollutionMultiplier = json['module_pollution_multiplier']
          ?.toDouble(),
      moduleQualityMultiplier = json['module_quality_multiplier']?.toDouble(),
      spoilTicksMultiplier = json['spoil_ticks_multiplier']?.toDouble(),
      beaconModuleSlotsBonus = json['beacon_module_slots_bonus'],
      craftingMachineModuleSlotsBonus =
          json['crafting_machine_module_slots_bonus'],
      miningDrillModuleSlotsBonus = json['mining_drill_module_slots_bonus'],
      labModuleSlotsBonus = json['lab_module_slots_bonus'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'draw_sprite_by_default': drawSpriteByDefault,
      'level': level,
      'next': next,
      'next_probability': nextProbability,
      'chain_probability': chainProbability,
      'previous_probability': previousProbability,
      'previous_chain_probability': previousChainProbability,
      'beacon_power_usage_multiplier': beaconPowerUsageMultiplier,
      'science_pack_drain_multiplier': sciencePackDrainMultiplier,
      'default_multiplier': defaultMultiplier,
      'inserter_speed_multiplier': inserterSpeedMultiplier,
      'fluid_wagon_capacity_mutliplier': fluidWagonCapacityMultiplier,
      'cargo_wagon_inventory_size_multiplier':
          cargoWagonInventorySizeMultiplier,
      'lab_research_speed_multiplier': labResearchSpeedMultiplier,
      'crafting_machine_speed_multiplier': craftingMachineSpeedMultiplier,
      'crafting_machine_energy_usage_multiplier':
          craftingMachineEnergyUsageMutliplier,
      'tool_durability_multiplier': toolDurabilityMultiplier,
      'science_capacity_multiplier': scienceCapacityMultiplier,
      'module_consumption_multiplier': moduleConsumptionMultiplier,
      'module_speed_multiplier': moduleSpeedMultiplier,
      'module_productivity_multiplier': moduleProductivityMultiplier,
      'module_pollution_multiplier': modulePollutionMultiplier,
      'module_quality_multiplier': moduleQualityMultiplier,
      'spoil_ticks_multiplier': spoilTicksMultiplier,
      'beacon_module_slots_bonus': beaconModuleSlotsBonus,
      'crafting_machine_module_slots_bonus': craftingMachineModuleSlotsBonus,
      'mining_drill_module_slots_bonus': miningDrillModuleSlotsBonus,
      'lab_module_slots_bonus': labModuleSlotsBonus,
    });
}
