part of 'prototypes.dart';

class Fluid extends Craftable {
  @override
  final FluidJson _json;

  // Delegating fields
  double get defaultTemperature => _json.defaultTemperature;
  double get maxTemperature => _json.maxTemperature ?? defaultTemperature;

  double get emissionsMultiplier => _json.emissionsMultiplier ?? 1;

  // Calculated fields
  final double heatCapacity;
  final double fuelValue;

  final SpentFluidSpecification? spentFluid;

  // Late fields
  Set<Fluid> get producedBySpending => _producedBySpending.value;
  Set<PoweredEntity> get producedInEntityBySpending =>
      _producedInEntityBySpending.value;

  Fluid.fromJsonObject(super.database, FluidJson super.json)
    : _json = json,
      heatCapacity = _convertStringToEnergy(json.heatCapacity ?? '1kJ'),
      fuelValue = _convertStringToEnergy(json.fuelValue),
      spentFluid = json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(database, json.spentFluid!)
          : null,
      super.fromJsonObject();

  late final ComplexRelationship<Set<Fluid>> _producedBySpending =
      ComplexRelationship(_database._resolveSpentFluids);
  late final ComplexRelationship<Set<PoweredEntity>>
  _producedInEntityBySpending = ComplexRelationship(
    _database._resolveSpentFluids,
  );

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...spentFluid?.getRelationships() ?? const [],
        _producedBySpending,
        _producedInEntityBySpending,
      ]);
}

class SpentFluidSpecification implements HasRelationships {
  final Database _database;
  final SpentFluidSpecificationJson _json;

  // Delegated fields
  double get amount => _json.amount ?? 1;
  double get temperature => _json.temperature ?? 0;

  // Late fields
  Fluid get fluid => _fluid.value;

  SpentFluidSpecification.fromJsonObject(this._database, this._json);

  late final SimpleRelationship<Fluid> _fluid = SimpleRelationship(
    () => _database.fluids[_json.name]!,
  );

  @override
  Iterable<Relationship> getRelationships() => [_fluid];
}

class FluidBox implements HasRelationships {
  final Database _database;
  final FluidBoxJson _json;

  // Late fields
  Fluid? get filter => _filter.value;

  FluidBox.fromJsonObject(this._database, this._json);

  late final SimpleRelationship<Fluid?> _filter = SimpleRelationship(
    () => _database.fluids[_json.filter],
  );

  @override
  Iterable<Relationship> getRelationships() => [_filter];
}
