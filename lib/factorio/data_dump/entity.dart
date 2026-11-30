part of 'data_dump.dart';

class EntityJson extends PrototypeWithIconJson {
  final MinablePropertiesJson? minable;
  final Map<String, double>? emissionsPerSecond;
  final String? nextUpgrade;
  final String? heatingEnergy;
  final List<ItemToPlaceJson>? placeableBy;

  EntityJson.fromJson(super.json)
    : minable = _deserialiseOrNullObject(
        json['minable'],
        MinablePropertiesJson.fromJson,
      ),
      emissionsPerSecond = _deserialiseStringToDoubleMap(
        json['emissions_per_second'],
      ),
      nextUpgrade = json['next_upgrade'],
      heatingEnergy = json['heating_energy'],
      placeableBy = _deserialisePlaceableBy(json['placeable_by']),
      super.fromJson();
}

class MinablePropertiesJson {
  final double miningTime;

  final List<ProductJson>? results;
  final String? result;

  final double? fluidAmount;
  final String? requiredFluid;

  final int? count;

  MinablePropertiesJson.fromJson(Map json)
    : miningTime = json['mining_time'].toDouble(),
      results = _deserialiseOrNullObjectList(
        json['results'],
        ProductJson.fromJson,
      ),
      result = json['result'],
      fluidAmount = json['fluid_amount']?.toDouble(),
      requiredFluid = json['required_fluid'],
      count = json['count'];
}

class ItemToPlaceJson {
  final String item;
  final int count;

  ItemToPlaceJson.fromJson(Map json)
    : item = json['item'],
      count = json['count'];
}

List<ItemToPlaceJson>? _deserialisePlaceableBy(dynamic json) {
  if (json is List) {
    return List.unmodifiableOf(json.cast<Map>().map(ItemToPlaceJson.fromJson));
  } else if (json is Map) {
    return List.unmodifiableOf([ItemToPlaceJson.fromJson(json)]);
  } else {
    return null;
  }
}
