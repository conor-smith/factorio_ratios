part of 'models.dart';

class Beacon extends Entity {
  @override
  final BeaconJson _json;

  // Delegated fields
  double get distributionEffectivity => _json.distributionEffectivity;
  double? get distributionEffectivityBonusPerQualityLevel =>
      _json.distributionEffectivityBonusPerQualityLevel;

  int get moduleSlots => _json.moduleSlots;
  bool get qualityAffectsModuleSlots =>
      _json.qualityAffectsModuleSlots ?? false;

  List<String> get allowedEffects => _json.allowedEffects ?? const [];
  List<String> get allowedModuleCategories =>
      _json.allowedModuleCategories ?? _database.allModuleCategories;

  List<double> get profile => _json.profile ?? const [1];
  String get beaconCounter => _json.beaconCounter ?? 'total';

  // Calculated fields
  final double energyUsage;
  final EnergySource energySource;

  Beacon.fromJsonObject(super.database, BeaconJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      super.fromJsonObject();
}
