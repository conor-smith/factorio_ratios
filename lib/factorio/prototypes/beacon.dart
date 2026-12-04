part of 'prototypes.dart';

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

  List<double> get profile => _json.profile ?? const [1];
  String get beaconCounter => _json.beaconCounter ?? 'total';

  // Calculated fields
  final double energyUsage;
  final EnergySource energySource;

  // Late fields
  List<String> get allowedModuleCategories => _allowedModuleCategories;

  late final List<String> _allowedModuleCategories;

  Beacon.fromJsonObject(BeaconJson super.json)
    : _json = json,
      energyUsage = _convertStringToEnergy(json.energyUsage),
      energySource = EnergySource.fromObjectJson(json.energySource),
      super.fromJsonObject();
}
