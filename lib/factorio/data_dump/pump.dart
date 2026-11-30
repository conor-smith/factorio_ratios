part of 'data_dump.dart';

class PumpJson extends EntityJson {
  final String? filter;
  final EnergySourceJson energySource;
  final String energyUsage;
  final double pumpingSpeed;

  PumpJson.fromJson(super.json)
    : filter = json['fluid_box']['filter'],
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      energyUsage = json['energy_usage'],
      pumpingSpeed = json['pumping_speed'].toDouble(),
      super.fromJson();
}
