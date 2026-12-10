part of 'data_dump.dart';

class PumpJson extends EntityJson {
  final FluidBoxJson fluidBox;
  final EnergySourceJson energySource;
  final String energyUsage;
  final double pumpingSpeed;

  PumpJson.fromJson(super.json)
    : fluidBox = FluidBoxJson.fromJson(json['fluid_box'] as Map),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      energyUsage = json['energy_usage'],
      pumpingSpeed = json['pumping_speed'].toDouble(),
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'fluid_box': fluidBox.toJson(),
      'pumping_speed': pumpingSpeed,
      'energy_source': energySource.toJson(),
      'energy_usage': energyUsage,
    });
}

class OffshorePumpJson extends EntityJson {
  final FluidBoxJson fluidBox;
  final double pumpingSpeed;
  final EnergySourceJson energySource;
  final String energyUsage;

  OffshorePumpJson.fromJson(super.json)
    : fluidBox = FluidBoxJson.fromJson(json['fluid_box'] as Map),
      pumpingSpeed = json['pumping_speed'].toDouble(),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      energyUsage = json['energy_usage'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'fluid_box': fluidBox.toJson(),
      'pumping_speed': pumpingSpeed,
      'energy_source': energySource.toJson(),
      'energy_usage': energyUsage,
    });
}
