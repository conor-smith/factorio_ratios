part of 'prototypes.dart';

class OffshorePump extends Entity implements PoweredEntity {
  @override
  final OffshorePumpJson _json;

  // Delegated fields
  double get pumpingSpeed => _json.pumpingSpeed;

  // Calculated fields
  final FluidBox fluidBox;
  @override
  final EnergySource energySource;
  @override
  final double energyUsage;

  OffshorePump.fromJsonObject(super.database, OffshorePumpJson super.json)
    : _json = json,
      fluidBox = FluidBox.fromJsonObject(database, json.fluidBox),
      energySource = EnergySource.fromObjectJson(database, json.energySource),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      super.fromJsonObject();

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...energySource.getRelationships(),
        ...fluidBox.getRelationships(),
      ]);
}
