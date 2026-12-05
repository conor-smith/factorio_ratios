part of 'prototypes.dart';

class Beacon extends Entity implements PoweredEntity {
  @override
  final BeaconJson _json;

  // Delegated fields
  double get distributionEffectivity => _json.distributionEffectivity;
  double? get distributionEffectivityBonusPerQualityLevel =>
      _json.distributionEffectivityBonusPerQualityLevel;

  int get moduleSlots => _json.moduleSlots;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  List<double> get profile => _json.profile ?? const [1];

  // Calculated fields
  final double energyUsage;
  @override
  final EnergySource energySource;

  final Set<EffectType> allowedEffects;

  final BeaconCounter beaconCounter;

  // Late fields
  Set<String> get allowedModuleCategories => _allowedModuleCategories;

  late final Set<String> _allowedModuleCategories;

  Beacon.fromJsonObject(BeaconJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(json.energySource),
      allowedEffects = Set.unmodifiable(
        (json.allowedEffects ?? const []).map(EffectType.fromJsonString),
      ),
      beaconCounter = BeaconCounter.fromJsonString(json.beaconCounter),
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    _allowedModuleCategories = _json.allowedModuleCategories != null
        ? Set.unmodifiable(_json.allowedModuleCategories!)
        : complexRelationships.allModuleCategories;

    energySource._buildRelationships(database, complexRelationships);
  }
}

enum BeaconCounter {
  total,
  sameType;

  static BeaconCounter fromJsonString(String? json) => switch (json) {
    'same_type' => sameType,
    _ => total,
  };
}
