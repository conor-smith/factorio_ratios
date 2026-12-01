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
}
