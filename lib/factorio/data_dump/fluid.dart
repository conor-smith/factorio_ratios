part of 'data_dump.dart';

class FluidJson extends PrototypeWithIconJson {
  final double defaultTemperature;
  final double? maxTemperature;
  final String? heatCapacity;
  final String? fuelValue;
  final double? emissionsMultiplier;
  final SpentFluidSpecificationJson? spentFluid;

  FluidJson.fromJson(super.json)
    : defaultTemperature = json['default_temperature'].toDouble(),
      maxTemperature = json['max_temperature']?.toDouble(),
      heatCapacity = json['heat_capacity'],
      fuelValue = json['fuel_value'],
      emissionsMultiplier = json['emissions_multiplier'],
      spentFluid = _deserialiseOrNullObject(
        json['spent_fluid'],
        SpentFluidSpecificationJson.fromJson,
      ),
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'default_temperature': defaultTemperature,
      'max_temperature': maxTemperature,
      'heat_capacity': heatCapacity,
      'fuel_value': fuelValue,
      'emissions_multiplier': emissionsMultiplier,
      'spent_fluid': spentFluid?.toJson(),
    });
}

class SpentFluidSpecificationJson implements JsonObject {
  final String name;
  final double? amount;
  final double? temperature;

  SpentFluidSpecificationJson.fromJson(Map json)
    : name = json['name'],
      amount = json['amount']?.toDouble(),
      temperature = json['temperature']?.toDouble();

  @override
  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount,
    'temperature': temperature,
  };
}

class FluidBoxJson implements JsonObject {
  final String? filter;

  FluidBoxJson.fromJson(Map json) : filter = json['filter'];

  @override
  Map<String, dynamic> toJson() => {'filter': filter};
}
