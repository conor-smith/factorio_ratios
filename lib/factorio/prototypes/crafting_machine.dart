part of 'prototypes.dart';

class CraftingMachine extends Entity {
  @override
  final CraftingMachineJson _json;

  // Delegated fields
  bool get qualityAffectsEnergyUsage =>
      _json.qualityAffectsEnergyUsage ?? false;

  double get craftingSpeed => _json.craftingSpeed;
  List<String> get craftingCategories => _json.craftingCategories;

  int get moduleSlots => _json.moduleSlots ?? 0;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  List<String> get allowedEffects => _json.allowedEffects ?? const [];

  // Calculated fields
  final double energyUsage;
  final EffectReceiver? effectReceiver;

  final List<FluidBox> fluidBoxes;

  final EnergySource energySource;

  // Late fields
  List<String> get allowedModuleCategories => _allowedModuleCategories;

  Map<Quality, double> get craftingSpeedQualityMultiplier =>
      _craftingSpeedQualityMultiplier;
  Map<Quality, int> get moduleSlotsQualityBonus => _moduleSlotsQualityBonus;
  Map<Quality, double> get energyUsageQualityMultiplier =>
      _energyUsageQualityMultiplier;

  late final List<String> _allowedModuleCategories;

  late final Map<Quality, double> _craftingSpeedQualityMultiplier;
  late final Map<Quality, int> _moduleSlotsQualityBonus;
  late final Map<Quality, double> _energyUsageQualityMultiplier;

  CraftingMachine.fromJsonObject(CraftingMachineJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      effectReceiver = json.effectReciever != null
          ? EffectReceiver.fromJsonObject(json.effectReciever!)
          : null,
      fluidBoxes = List.unmodifiableOf(
        (json.fluidBoxes ?? const []).map(
          (fbJson) => FluidBox.fromJsonObject(fbJson),
        ),
      ),
      energySource = EnergySource.fromObjectJson(json.energySource),
      super.fromJsonObject();
}

abstract class EnergySource {
  EnergySourceJson get _json;

  // Delegated fields
  String get type => _json.type;
  Map<String, double> get emissionsPerMinute =>
      _json.emissionsPerMinute ?? const {};

  const EnergySource();

  factory EnergySource.fromObjectJson(EnergySourceJson json) =>
      switch (json.type) {
        'electric' => ElectricEnergySource.fromJsonObject(
          json as ElectricEnergySourceJson,
        ),
        'burner' => BurnerEnergySource.fromJsonObject(
          json as BurnerEnergySourceJson,
        ),
        'heat' => HeatEnergySource.fromJsonObject(json as HeatEnergySourceJson),
        'fluid' => FluidEnergySource.fromJsonObject(
          json as FluidEnergySourceJson,
        ),
        _ => VoidEnergySource.fromJsonObject(json as VoidEnergySourceJson),
      };
}

class ElectricEnergySource extends EnergySource {
  @override
  final ElectricEnergySourceJson _json;

  // Calculated fields
  final double drain;

  ElectricEnergySource.fromJsonObject(this._json)
    : drain = _convertStringToEnergy(_json.drain);
}

class BurnerEnergySource extends EnergySource {
  @override
  final BurnerEnergySourceJson _json;

  // Delegated fields
  double get effectivity => _json.effectivity ?? 1;
  String get burnerUsage => _json.burnerUsage ?? 'fuel';
  List<String> get fuelCategories => _json.fuelCategories ?? const ['chemical'];
  bool get hideFromStats => _json.hideFromStats ?? false;

  BurnerEnergySource.fromJsonObject(this._json);
}

class HeatEnergySource extends EnergySource {
  @override
  final HeatEnergySourceJson _json;

  // Calculated fields
  final double specificHeat;
  final double maxTransfer;

  HeatEnergySource.fromJsonObject(this._json)
    : specificHeat = _convertStringToEnergy(_json.specificHeat),
      maxTransfer = _convertStringToEnergy(_json.maxTransfer);
}

class FluidEnergySource extends EnergySource {
  @override
  final FluidEnergySourceJson _json;

  // Delegated fields
  double get effectivity => _json.effectivity ?? 1;
  bool get burnsFluid => _json.burnsFluid ?? false;
  bool get scaleFluidUsage => _json.scaleFluidUsage ?? false;
  bool get hideFromStats => _json.hideFromStats ?? false;
  double get fluidUsagePerTick => _json.fluidUsagePerTick ?? 0;
  double? get maximumTemperature => _json.maximumInputTemperature;
  double? get minimumInputTemperature => _json.minimumInputTemperature;
  double? get maximumInputTemperature => _json.maximumInputTemperature;

  // Calculated fields
  final FluidBox fluidBox;
  final SpentFluidSpecification? spentFluid;

  FluidEnergySource.fromJsonObject(this._json)
    : fluidBox = FluidBox.fromJsonObject(_json.fluidBox),
      spentFluid = _json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(_json.spentFluid!)
          : null;
}

class VoidEnergySource extends EnergySource {
  @override
  final VoidEnergySourceJson _json;

  VoidEnergySource.fromJsonObject(this._json);
}
