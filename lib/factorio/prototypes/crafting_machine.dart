part of 'prototypes.dart';

class CraftingMachine extends Entity implements PoweredEntity {
  @override
  final CraftingMachineJson _json;

  // Delegated fields
  bool get qualityAffectsEnergyUsage =>
      _json.qualityAffectsEnergyUsage ?? false;

  double get craftingSpeed => _json.craftingSpeed;

  int get moduleSlots => _json.moduleSlots ?? 0;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  // Calculated fields
  final Set<String> craftingCategories;

  final double energyUsage;
  final EffectReceiver? effectReceiver;

  final List<FluidBox> fluidBoxes;

  final Set<EffectType> allowedEffects;

  @override
  final EnergySource energySource;

  // Late fields
  Set<String> get allowedModuleCategories => _allowedModuleCategories;

  Map<Quality, double> get craftingSpeedQualityMultiplier =>
      _craftingSpeedQualityMultiplier;
  Map<Quality, int> get moduleSlotsQualityBonus => _moduleSlotsQualityBonus;
  Map<Quality, double> get energyUsageQualityMultiplier =>
      _energyUsageQualityMultiplier;

  late final Set<String> _allowedModuleCategories;

  late final Map<Quality, double> _craftingSpeedQualityMultiplier;
  late final Map<Quality, int> _moduleSlotsQualityBonus;
  late final Map<Quality, double> _energyUsageQualityMultiplier;

  CraftingMachine.fromJsonObject(CraftingMachineJson super.json)
    : _json = json,
      craftingCategories = Set.unmodifiable(json.craftingCategories),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      effectReceiver = json.effectReciever != null
          ? EffectReceiver.fromJsonObject(json.effectReciever!)
          : null,
      fluidBoxes = List.unmodifiableOf(
        (json.fluidBoxes ?? const []).map(
          (fbJson) => FluidBox.fromJsonObject(fbJson),
        ),
      ),
      allowedEffects = json.allowedEffects != null
          ? Set.unmodifiable(
              json.allowedEffects!.map(EffectType.fromJsonString),
            )
          : const {},
      energySource = EnergySource.fromObjectJson(json.energySource),
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    energySource._buildRelationships(database, complexRelationships);
    for (var fluidBox in fluidBoxes) {
      fluidBox._buildRelationships(database);
    }

    _allowedModuleCategories = _json.allowedModuleCategories != null
        ? Set.unmodifiable(_json.allowedModuleCategories!)
        : complexRelationships.allModuleCategories;

    _craftingSpeedQualityMultiplier = _convertStringKeysToPrototypes(
      _json.craftingSpeedQualityMultiplier,
      database.qualities,
    );
    _moduleSlotsQualityBonus = _convertStringKeysToPrototypes(
      _json.moduleSlotsQualityBonus,
      database.qualities,
    );
    _energyUsageQualityMultiplier = _convertStringKeysToPrototypes(
      _json.energyUsageQualityMultiplier,
      database.qualities,
    );
  }
}

abstract class EnergySource {
  EnergySourceType get type;
  EnergySourceJson get _json;

  bool get consumesElectricPower => false;
  Set<Craftable> get acceptedFuels => const {};

  // Delegated fields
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

  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {}
}

class ElectricEnergySource extends EnergySource {
  @override
  final ElectricEnergySourceJson _json;

  @override
  EnergySourceType get type => EnergySourceType.electric;
  @override
  bool get consumesElectricPower => true;

  // Calculated fields
  final double drain;

  ElectricEnergySource.fromJsonObject(this._json)
    : drain = _convertStringToEnergy(_json.drain);
}

class BurnerEnergySource extends EnergySource {
  @override
  final BurnerEnergySourceJson _json;

  @override
  EnergySourceType get type => EnergySourceType.burner;

  // Delegated fields
  double get effectivity => _json.effectivity ?? 1;
  String get burnerUsage => _json.burnerUsage ?? 'fuel';
  bool get hideFromStats => _json.hideFromStats ?? false;

  // Calculated fields
  final Set<String> fuelCategories;

  // Late fields
  @override
  Set<Item> get acceptedFuels => _acceptedFuels;

  late final Set<Item> _acceptedFuels;

  BurnerEnergySource.fromJsonObject(this._json)
    : fuelCategories = _json.fuelCategories != null
          ? Set.unmodifiable(_json.fuelCategories!)
          : const {'chemical'};

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    _acceptedFuels = Set.unmodifiable(
      fuelCategories.expand(
        (category) =>
            complexRelationships.fuelCategoriesToItems[category] ?? const {},
      ),
    );
  }
}

class HeatEnergySource extends EnergySource {
  @override
  final HeatEnergySourceJson _json;

  @override
  EnergySourceType get type => EnergySourceType.heat;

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

  @override
  EnergySourceType get type => EnergySourceType.fluid;

  // Delegated fields
  double get effectivity => _json.effectivity ?? 1;
  bool get burnsFluid => _json.burnsFluid ?? false;
  bool get scaleFluidUsage => _json.scaleFluidUsage ?? false;
  bool get hideFromStats => _json.hideFromStats ?? false;
  double get fluidUsagePerTick => _json.fluidUsagePerTick ?? 0;
  double? get maximumTemperature => _json.maximumInputTemperature;
  double get minimumInputTemperature =>
      _json.minimumInputTemperature ?? double.negativeInfinity;
  double get maximumInputTemperature =>
      _json.maximumInputTemperature ?? double.infinity;

  // Calculated fields
  final FluidBox fluidBox;
  final SpentFluidSpecification? spentFluid;

  // Late fields
  @override
  Set<Fluid> get acceptedFuels => _acceptedFuels;

  late final Set<Fluid> _acceptedFuels;

  FluidEnergySource.fromJsonObject(this._json)
    : fluidBox = FluidBox.fromJsonObject(_json.fluidBox),
      spentFluid = _json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(_json.spentFluid!)
          : null;

  // TODO
  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    fluidBox._buildRelationships(database);

    spentFluid?._buildRelationship(database);

    _acceptedFuels = fluidBox.filter != null
        ? Set.unmodifiable({fluidBox.filter!})
        : Set.unmodifiable(
            database.fluids.values.where(
              (fluid) =>
                  fluid.maxTemperature >= minimumInputTemperature ||
                  fluid.defaultTemperature <= maximumInputTemperature,
            ),
          );
  }
}

class VoidEnergySource extends EnergySource {
  @override
  final VoidEnergySourceJson _json;

  @override
  EnergySourceType get type => EnergySourceType.voidType;

  VoidEnergySource.fromJsonObject(this._json);
}

// Unfortunately, void is a reserved word
enum EnergySourceType { electric, burner, heat, fluid, voidType }

Map<P, V> _convertStringKeysToPrototypes<P extends Prototype, V>(
  Map<String, V>? inputJson,
  Map<String, P> prototypeMap,
) {
  if (inputJson == null) {
    return const {};
  } else {
    return Map.unmodifiableOf(
      inputJson.map(
        (prototypeName, value) => MapEntry(prototypeMap[prototypeName]!, value),
      ),
    );
  }
}
