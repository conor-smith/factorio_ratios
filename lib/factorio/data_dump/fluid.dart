part of 'data_dump.dart';

class FluidJson extends PrototypeWithIconJson {
  final double defaultTemperature;
  final double? maxTemperature;
  final String? heatCapacity;
  final String? fuelValue;
  final SpentFluidSpecificationJson? spentFluid;

  FluidJson.fromJson(super.json)
    : defaultTemperature = json['default_temperature'].toDouble(),
      maxTemperature = json['max_temperature']?.toDouble(),
      heatCapacity = json['heat_capacity'],
      fuelValue = json['fuel_value'],
      spentFluid = _deserialiseOrNullObject(
        json['spent_fluid'],
        SpentFluidSpecificationJson.fromJson,
      ),
      super.fromJson();
}

class SpentFluidSpecificationJson {
  final String name;
  final double? amount;
  final double? temperature;

  SpentFluidSpecificationJson.fromJson(Map json)
    : name = json['name'],
      amount = json['amount']?.toDouble(),
      temperature = json['temperature']?.toDouble();
}

class FluidBoxJson {
  final String? filter;

  FluidBoxJson.fromJson(Map json) : filter = json['filter'];
}
