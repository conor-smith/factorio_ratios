part of 'data_dump.dart';

class MiningDrillJson extends EntityJson {
  final String energyUsage;
  final double miningSpeed;
  final EnergySourceJson energySource;

  final List<String> resourceCategories;

  final String? filter;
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
      filter = json['input_fluid_box']?['filter'],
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
}
