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

  final EffectReceiver? effectReceiver;

  final List<FluidBox> fluidBoxes;

  final Set<EffectType> allowedEffects;

  @override
  final double energyUsage;
  @override
  final EnergySource energySource;

  // Late fields
  Set<String> get allowedModuleCategories => _allowedModuleCategories.value;

  Set<Recipe> get allowedRecipes => _allowedRecipes.value;

  Map<Quality, double> get craftingSpeedQualityMultiplier =>
      _craftingSpeedQualityMultiplier.value;
  Map<Quality, int> get moduleSlotsQualityBonus =>
      _moduleSlotsQualityBonus.value;
  Map<Quality, double> get energyUsageQualityMultiplier =>
      _energyUsageQualityMultiplier.value;

  late final SimpleRelationship<Set<String>> _allowedModuleCategories =
      SimpleRelationship(
        () => _json.allowedModuleCategories != null
            ? Set.unmodifiable(_json.allowedModuleCategories!)
            : _database.allModuleCategories,
      );

  late final ComplexRelationship<Set<Recipe>> _allowedRecipes =
      ComplexRelationship(_database._resolveMachineToRecipes);

  late final SimpleRelationship<Map<Quality, double>>
  _craftingSpeedQualityMultiplier = SimpleRelationship(
    () => _convertStringToQualityMap(_json.craftingSpeedQualityMultiplier),
  );
  late final SimpleRelationship<Map<Quality, int>> _moduleSlotsQualityBonus =
      SimpleRelationship(
        () => _convertStringToQualityMap(_json.moduleSlotsQualityBonus),
      );
  late final SimpleRelationship<Map<Quality, double>>
  _energyUsageQualityMultiplier = SimpleRelationship(
    () => _convertStringToQualityMap(_json.energyUsageQualityMultiplier),
  );

  CraftingMachine.fromJsonObject(super.database, CraftingMachineJson super.json)
    : _json = json,
      craftingCategories = Set.unmodifiable(json.craftingCategories),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      effectReceiver = json.effectReciever != null
          ? EffectReceiver.fromJsonObject(json.effectReciever!)
          : null,
      fluidBoxes = List.unmodifiableOf(
        (json.fluidBoxes ?? const []).map(
          (fbJson) => FluidBox.fromJsonObject(database, fbJson),
        ),
      ),
      allowedEffects = json.allowedEffects != null
          ? Set.unmodifiable(
              json.allowedEffects!.map(EffectType.fromJsonString),
            )
          : const {},
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      super.fromJsonObject();

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...energySource.getRelationships(),
        ...fluidBoxes.expand((box) => box.getRelationships()),
        _allowedModuleCategories,
        _allowedRecipes,
        _craftingSpeedQualityMultiplier,
        _moduleSlotsQualityBonus,
        _energyUsageQualityMultiplier,
      ]);

  Map<Quality, T> _convertStringToQualityMap<T>(Map<String, T>? stringMap) =>
      stringMap != null
      ? Map.unmodifiableOf(
          stringMap.map(
            (qualityName, value) =>
                MapEntry(_database.qualities[qualityName]!, value),
          ),
        )
      : const {};
}

abstract class EnergySource implements HasRelationships {
  EnergySourceType get type;
  EnergySourceJson get _json;

  bool get consumesElectricPower => false;
  Set<Craftable> get acceptedFuels => const {};

  // Delegated fields
  Map<String, double> get emissionsPerMinute =>
      _json.emissionsPerMinute ?? const {};

  const EnergySource();

  factory EnergySource.fromObjectJson(
    Database database,
    EnergySourceJson json,
  ) => switch (json.type) {
    'electric' => ElectricEnergySource.fromJsonObject(
      json as ElectricEnergySourceJson,
    ),
    'burner' => BurnerEnergySource.fromJsonObject(
      database,
      json as BurnerEnergySourceJson,
    ),
    'heat' => HeatEnergySource.fromJsonObject(json as HeatEnergySourceJson),
    'fluid' => FluidEnergySource.fromJsonObject(
      database,
      json as FluidEnergySourceJson,
    ),
    _ => VoidEnergySource.fromJsonObject(json as VoidEnergySourceJson),
  };

  @override
  Iterable<Relationship> getRelationships() => const [];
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
  final Database _database;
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
  Set<Item> get acceptedFuels => _acceptedFuels.value;

  late final ComplexRelationship<Set<Item>> _acceptedFuels =
      ComplexRelationship(_database._resolveFuelCategoryRelationships);

  BurnerEnergySource.fromJsonObject(this._database, this._json)
    : fuelCategories = _json.fuelCategories != null
          ? Set.unmodifiable(_json.fuelCategories!)
          : const {'chemical'};

  @override
  Iterable<Relationship> getRelationships() => [_acceptedFuels];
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
  Set<Fluid> get acceptedFuels => _acceptedFuels.value;

  late final SimpleRelationship<Set<Fluid>> _acceptedFuels = SimpleRelationship(
    () {
      var fluid = fluidBox.filter;

      if (fluid != null) {
        return Set.unmodifiable([fluid]);
      } else {
        return const {};
      }
    },
  );

  FluidEnergySource.fromJsonObject(Database database, this._json)
    : fluidBox = FluidBox.fromJsonObject(database, _json.fluidBox),
      spentFluid = _json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(database, _json.spentFluid!)
          : null;

  @override
  Iterable<Relationship> getRelationships() => [
    ...fluidBox.getRelationships(),
    ...spentFluid?.getRelationships() ?? const [],
    _acceptedFuels,
  ];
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
