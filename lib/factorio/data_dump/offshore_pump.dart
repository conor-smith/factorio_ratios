part of 'data_dump.dart';

class OffshorePumpJson extends EntityJson {
  final String? filter;
  final double pumpingSpeed;
  final EnergySourceJson energySource;
  final String energyUsage;

  OffshorePumpJson.fromJson(super.json)
    : filter = json['fluid_box']['filter'],
      pumpingSpeed = json['pumping_speed'].toDouble(),
      energySource = EnergySourceJson.fromJson(json['energy_source'] as Map),
      energyUsage = json['energy_usage'],
      super.fromJson();
}
