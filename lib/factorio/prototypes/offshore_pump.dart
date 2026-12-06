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
  final double energyUsage;

  OffshorePump.fromJsonObject(OffshorePumpJson super.json)
    : _json = json,
      fluidBox = FluidBox.fromJsonObject(json.fluidBox),
      energySource = EnergySource.fromObjectJson(json.energySource),
      energyUsage = _convertStringToEnergy(json.energyUsage),
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    fluidBox._buildRelationships(database);
    energySource._buildRelationships(database, complexRelationships);
  }
}
