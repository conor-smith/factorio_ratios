part of 'prototypes.dart';

class CargoWagon extends Entity {
  @override
  final CargoWagonJson _json;

  // Delegated fields
  int get inventorySize => _json.inventorySize;
  bool get qualityAffectsInventorySize =>
      _json.qualityAffectsInventorySize ?? false;

  CargoWagon.fromJsonObject(super.database, CargoWagonJson super.json)
    : _json = json,
      super.fromJsonObject();
}

class FluidWagon extends Entity {
  @override
  final FluidWagonJson _json;

  // Delegated fields
  double get capacity => _json.capacity;
  bool get qualityAffectsCapacity => _json.qualityAffectsCapacity ?? false;

  FluidWagon.fromJsonObject(super.database, FluidWagonJson super.json)
    : _json = json,
      super.fromJsonObject();
}
