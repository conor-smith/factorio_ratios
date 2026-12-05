part of 'prototypes.dart';

class MiningDrill extends Entity implements PoweredEntity {
  @override
  final MiningDrillJson _json;

  // Delegated fields
  double get miningSpeed => _json.miningSpeed;

  double? get minimumInputTemperature => _json.minimumInputTemperature;
  double? get maximumInputTemperature => _json.maximumInputTemperature;

  int get moduleSlots => _json.moduleSlots ?? 0;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  // Calculated fields
  final double energyUsage;
  @override
  final EnergySource energySource;

  final Set<String> resourceCategories;

  final FluidBox? outputFluidBox;
  final FluidBox? inputFluidBox;

  final EffectReceiver? effectReceiver;
  final Set<EffectType> allowedEffects;

  // Late fields

  Set<String> get allowedModuleCategories => _allowedModuleCategories;

  Set<ResourceEntity> get allowedResources => _allowedResources;

  late final Set<String> _allowedModuleCategories;

  late final Set<ResourceEntity> _allowedResources;

  MiningDrill.fromJsonObject(MiningDrillJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(json.energySource),
      resourceCategories = Set.unmodifiable(json.resourceCategories),
      outputFluidBox = json.outputFluidBox != null
          ? FluidBox.fromJsonObject(json.outputFluidBox!)
          : null,
      inputFluidBox = json.inputFluidBox != null
          ? FluidBox.fromJsonObject(json.inputFluidBox!)
          : null,
      effectReceiver = json.effectReceiver != null
          ? EffectReceiver.fromJsonObject(json.effectReceiver!)
          : null,
      allowedEffects = json.allowedEffects != null
          ? Set.unmodifiable(
              json.allowedEffects!.map(EffectType.fromJsonString),
            )
          : Set.unmodifiable(EffectType.values),
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    energySource._buildRelationships(database, complexRelationships);

    outputFluidBox?._buildRelationships(database);
    inputFluidBox?._buildRelationships(database);

    _allowedModuleCategories = _json.allowedModuleCategories != null
        ? Set.unmodifiable(_json.allowedModuleCategories!)
        : complexRelationships.allModuleCategories;

    _allowedResources = Set.unmodifiable(
      resourceCategories.expand(
        (category) =>
            complexRelationships.resourceCategoriesToResources[category] ??
            const {},
      ),
    );
  }
}
