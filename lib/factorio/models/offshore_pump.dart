part of 'models.dart';

class OffshorePump extends Entity {
  @override
  final OffshorePumpJson _json;

  // Delegated fields
  double get pumpingSpeed => _json.pumpingSpeed;

  // Calculated fields
  final FluidBox fluidBox;
  final EnergySource energySource;
  final double energyUsage;

  OffshorePump(super.database, OffshorePumpJson super.json)
    : _json = json,
      fluidBox = FluidBox.fromJsonObject(database, json.fluidBox),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      super.fromJsonObject();
}
