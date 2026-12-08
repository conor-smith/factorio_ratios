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
  @override
  final double energyUsage;
  @override
  final EnergySource energySource;

  final Set<String> resourceCategories;

  final FluidBox? outputFluidBox;
  final FluidBox? inputFluidBox;

  final EffectReceiver? effectReceiver;
  final Set<EffectType> allowedEffects;

  // Late fields

  Set<String> get allowedModuleCategories => _allowedModuleCategories.value;

  Set<ResourceEntity> get allowedResources => _allowedResources.value;

  late final SimpleRelationship<Set<String>> _allowedModuleCategories =
      SimpleRelationship(
        () => _json.allowedModuleCategories != null
            ? Set.unmodifiable(_json.allowedModuleCategories!)
            : _database.allModuleCategories,
      );

  late final SimpleRelationship<Set<ResourceEntity>> _allowedResources =
      SimpleRelationship(
        () => Set.unmodifiable(
          _database.resources.values.where(
            (resource) => resourceCategories.contains(resource.category),
          ),
        ),
      );

  MiningDrill.fromJsonObject(super.database, MiningDrillJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      resourceCategories = Set.unmodifiable(json.resourceCategories),
      outputFluidBox = json.outputFluidBox != null
          ? FluidBox.fromJsonObject(database, json.outputFluidBox!)
          : null,
      inputFluidBox = json.inputFluidBox != null
          ? FluidBox.fromJsonObject(database, json.inputFluidBox!)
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
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...inputFluidBox?.getRelationships() ?? const [],
        ...outputFluidBox?.getRelationships() ?? const [],
        ...energySource.getRelationships(),
        _allowedModuleCategories,
        _allowedResources,
      ]);
}
