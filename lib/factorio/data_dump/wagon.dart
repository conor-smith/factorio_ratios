part of 'data_dump.dart';

class CargoWagonJson extends EntityJson {
  final int inventorySize;
  final bool? qualityAffectsInventorySize;

  CargoWagonJson.fromJson(super.json)
    : inventorySize = json['inventory_size'],
      qualityAffectsInventorySize = json['quality_affects_inventory_size'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'inventory_size': inventorySize,
      'quality_affects_inventory_size': qualityAffectsInventorySize,
    });
}

class FluidWagonJson extends EntityJson {
  final double capacity;
  final bool? qualityAffectsCapacity;

  FluidWagonJson.fromJson(super.json)
    : capacity = json['capacity'].toDouble(),
      qualityAffectsCapacity = json['quality_affects_capacity'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'capacity': capacity,
      'quality_affects_capacity': qualityAffectsCapacity,
    });
}
