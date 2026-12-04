part of 'prototypes.dart';

class Pump extends Entity {
  @override
  final PumpJson _json;

  // Delegated fields
  double get pumpingSpeed => _json.pumpingSpeed;

  // Calculated fields
  final FluidBox fluidBox;
  final EnergySource energySource;
  final double energyUsage;

  Pump(PumpJson super.json)
    : _json = json,
      fluidBox = FluidBox.fromJsonObject(json.fluidBox),
      energySource = EnergySource.fromObjectJson(json.energySource),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      super.fromJsonObject();
}
