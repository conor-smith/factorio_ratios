part of 'models.dart';

class CraftingMachine extends Entity {
  @override
  final CraftingMachineJson _json;

  // Delegated fields
  bool get qualityAffectsEnergyUsage =>
      _json.qualityAffectsEnergyUsage ?? false;

  double get craftingSpeed => _json.craftingSpeed;
  List<String> get craftingCategories => _json.craftingCategories;

  EnergySourceJson get energySource => _json.energySource;

  int get moduleSlots => _json.moduleSlots ?? 0;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  List<String> get allowedEffects => _json.allowedEffects ?? const [];
  List<String> get allowedModuleCategories =>
      _json.allowedModuleCategories ?? _database.allModuleCategories;

  // Calculated fields
  final double energyUsage;
  final EffectReceiver? effectReceiver;

  // Late fields
  late final Map<Quality, double> craftingSpeedQualityMultiplier;
  late final Map<Quality, int> moduleSlotsQualityBonus;
  late final Map<Quality, double> energyUsageQualityMultiplier;

  CraftingMachine.fromJsonObject(super.database, CraftingMachineJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      effectReceiver = json.effectReciever != null
          ? EffectReceiver.fromJsonObject(json.effectReciever!)
          : null,
      super.fromJsonObject();
}
