part of 'models.dart';

class MiningDrill extends Entity {
  @override
  final MiningDrillJson _json;

  // Delegated fields
  double get miningSpeed => _json.miningSpeed;

  List<String> get resourceCategories => _json.resourceCategories;

  double? get minimumInputTemperature => _json.minimumInputTemperature;
  double? get maximumInputTemperature => _json.maximumInputTemperature;

  int get moduleSlots => _json.moduleSlots ?? 0;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;
  List<String> get allowedEffects =>
      _json.allowedEffects ?? _database.allEffects;
  List<String> get allowedModuleCategories =>
      _json.allowedModuleCategories ?? _database.allModuleCategories;

  // Calculated fields
  final double energyUsage;
  final EnergySource energySource;

  final FluidBox? outputFluidBox;
  final FluidBox? inputFluidBox;

  final EffectReceiver? effectReceiver;

  MiningDrill.fromJsonObject(super.database, MiningDrillJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      outputFluidBox = json.outputFluidBox != null
          ? FluidBox.fromJsonObject(database, json.outputFluidBox!)
          : null,
      inputFluidBox = json.inputFluidBox != null
          ? FluidBox.fromJsonObject(database, json.inputFluidBox!)
          : null,
      effectReceiver = json.effectReceiver != null
          ? EffectReceiver.fromJsonObject(json.effectReceiver!)
          : null,
      super.fromJsonObject();
}
