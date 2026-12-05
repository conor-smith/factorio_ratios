part of 'prototypes.dart';

class Fluid extends PrototypeWithIcon implements Craftable {
  @override
  final FluidJson _json;

  // Delegating fields
  double get defaultTemperature => _json.defaultTemperature;
  double get maxTemperature => _json.maxTemperature ?? defaultTemperature;

  // Calculated fields
  final double heatCapacity;
  final double fuelValue;

  final SpentFluidSpecification? spentFluid;

  // Late fields
  @override
  Set<Recipe> get consumedBy => _consumedBy;
  @override
  Set<Recipe> get producedBy => _producedBy;

  late final Set<Recipe> _consumedBy;
  late final Set<Recipe> _producedBy;

  Fluid.fromJsonObject(FluidJson super.json)
    : _json = json,
      heatCapacity = _convertStringToEnergy(json.heatCapacity ?? '1kJ'),
      fuelValue = _convertStringToEnergy(json.fuelValue),
      spentFluid = json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(json.spentFluid!)
          : null,
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    spentFluid?._buildRelationship(database);

    _consumedBy = complexRelationships.itemsToConsumedBy[this] ?? const {};
    _producedBy = complexRelationships.itemsToProducedBy[this] ?? const {};
  }
}

class SpentFluidSpecification {
  final SpentFluidSpecificationJson _json;

  // Delegated fields
  double get amount => _json.amount ?? 1;
  double get temperature => _json.temperature ?? 0;

  // Late fields
  Fluid get fluid => _fluid;

  late final Fluid _fluid;

  SpentFluidSpecification.fromJsonObject(this._json);

  void _buildRelationship(Database database) =>
      _fluid = database.fluids[_json.name]!;
}

class FluidBox {
  final FluidBoxJson _json;

  // Late fields
  Fluid? get filter => _filter;

  late final Fluid? _filter;

  FluidBox.fromJsonObject(this._json);

  void _buildRelationships(Database database) =>
      _filter = database.fluids[_json.filter];
}
