part of 'data_dump.dart';

class MiningDrillJson extends EntityJson {
  final String energyUsage;
  final double miningSpeed;
  final EnergySourceJson energySource;

  final List<String> resourceCategories;

  final FluidBoxJson? outputFluidBox;
  final FluidBoxJson? inputFluidBox;
  final double? minimumInputTemperature;
  final double? maximumInputTemperature;

  final EffectReceiverJson? effectReceiver;
  final int? moduleSlots;
  final bool? qualityAffectsModuleSlots;
  final List<String>? allowedEffects;
  final List<String>? allowedModuleCategories;

  MiningDrillJson.fromJson(super.json)
    : energyUsage = json['energy_usage'],
      miningSpeed = json['mining_speed'].toDouble(),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      resourceCategories = _deserialiseStringList(json['resource_categories'])!,
      outputFluidBox = _deserialiseOrNullObject(
        json['output_fluid_box'],
        FluidBoxJson.fromJson,
      ),
      inputFluidBox = _deserialiseOrNullObject(
        json['input_fluid_box'],
        FluidBoxJson.fromJson,
      ),
      minimumInputTemperature = json['minimum_input_temperature']?.toDouble(),
      maximumInputTemperature = json['maximum_input_temperature']?.toDouble(),
      effectReceiver = _deserialiseOrNullObject(
        json['effect_receiver'],
        EffectReceiverJson.fromJson,
      ),
      moduleSlots = json['module_slots'],
      qualityAffectsModuleSlots = json['quality_affect_module_slots'],
      allowedEffects = _deserialiseAllowedEffects(json['allowed_effects']),
      allowedModuleCategories = _deserialiseStringList(
        json['allowed_module_categories'],
      ),
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'energy_usage': energyUsage,
      'energy_source': energySource.toJson(),
      'resource_categories': resourceCategories,
      'output_fluid_box': outputFluidBox?.toJson(),
      'input_fluid_box': inputFluidBox?.toJson(),
      'minimum_input_temperature': minimumInputTemperature,
      'maximum_input_temperature': maximumInputTemperature,
      'effect_receiver': effectReceiver?.toJson(),
      'module_slots': moduleSlots,
      'quality_affects_module_slots': qualityAffectsModuleSlots,
      'allowed_effects': allowedEffects,
      'allowed_module_categories': allowedModuleCategories,
    });
}
