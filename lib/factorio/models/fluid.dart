part of 'models.dart';

class Fluid extends UsableInRecipes {
  @override
  final FluidJson _json;

  // Delegating fields
  double get defaultTemperature => _json.defaultTemperature;
  double get maxTemperature => _json.maxTemperature ?? defaultTemperature;

  // Calculated fields
  final double heatCapacity;
  final double fuelValue;

  final SpentFluidSpecification? spentFluid;

  Fluid.fromJsonObject(super.database, FluidJson super.json)
    : _json = json,
      heatCapacity = _convertStringToEnergy(json.heatCapacity ?? '1kJ'),
      fuelValue = _convertStringToEnergy(json.fuelValue),
      spentFluid = json.spentFluid != null
          ? SpentFluidSpecification.fromJsonObject(database, json.spentFluid!)
          : null,
      super.fromJsonObject();
}

class SpentFluidSpecification {
  final Database _database;
  final SpentFluidSpecificationJson _json;

  // Delegated fields
  double get amount => _json.amount ?? 1;
  double get temperature => _json.temperature ?? 0;

  // Late fields
  late final Fluid fluid;

  SpentFluidSpecification.fromJsonObject(this._database, this._json);
}

class FluidBox {
  final Database _database;
  final FluidBoxJson _json;

  // Late fields
  late final Fluid? filter;

  FluidBox.fromJsonObject(this._database, this._json);
}
