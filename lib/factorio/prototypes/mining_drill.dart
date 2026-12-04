part of 'prototypes.dart';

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

  // Calculated fields
  final double energyUsage;
  final EnergySource energySource;

  final FluidBox? outputFluidBox;
  final FluidBox? inputFluidBox;

  final EffectReceiver? effectReceiver;

  // Late fields
  List<String> get allowedEffects => _allowedEffects;
  List<String> get allowedModuleCategories => _allowedModuleCategories;

  late final List<String> _allowedEffects;
  late final List<String> _allowedModuleCategories;

  MiningDrill.fromJsonObject(MiningDrillJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(json.energySource),
      outputFluidBox = json.outputFluidBox != null
          ? FluidBox.fromJsonObject(json.outputFluidBox!)
          : null,
      inputFluidBox = json.inputFluidBox != null
          ? FluidBox.fromJsonObject(json.inputFluidBox!)
          : null,
      effectReceiver = json.effectReceiver != null
          ? EffectReceiver.fromJsonObject(json.effectReceiver!)
          : null,
      super.fromJsonObject();
}
