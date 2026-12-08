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
  @override
  final double energyUsage;
  @override
  final EnergySource energySource;

  final Set<EffectType> allowedEffects;

  final BeaconCounter beaconCounter;

  // Late fields
  Set<String> get allowedModuleCategories => _allowedModuleCategories.value;

  late final SimpleRelationship<Set<String>> _allowedModuleCategories =
      SimpleRelationship(
        () => _json.allowedModuleCategories != null
            ? Set.unmodifiable(_json.allowedModuleCategories!)
            : _database.allModuleCategories,
      );

  Beacon.fromJsonObject(super.database, BeaconJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      allowedEffects = Set.unmodifiable(
        (json.allowedEffects ?? const []).map(EffectType.fromJsonString),
      ),
      beaconCounter = BeaconCounter.fromJsonString(json.beaconCounter),
      super.fromJsonObject();

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...energySource.getRelationships(),
        _allowedModuleCategories,
      ]);
}

enum BeaconCounter {
  total,
  sameType;

  static BeaconCounter fromJsonString(String? json) => switch (json) {
    'same_type' => sameType,
    _ => total,
  };
}
