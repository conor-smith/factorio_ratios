part of 'data_dump.dart';

abstract class EntityJson extends PrototypeWithIconJson {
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

  @override
  Map<String, dynamic> _toJson() => super._toJson()
    ..addAll({
      'minable': minable?.toJson(),
      'emissions_per_second': emissionsPerSecond,
      'next_upgrade': nextUpgrade,
      'heating_energy': heatingEnergy,
      'placeableBy': placeableBy
          ?.map((itemToPlace) => itemToPlace.toJson())
          .toList(growable: false),
    });
}

class MinablePropertiesJson implements JsonObject {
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

  @override
  Map<String, dynamic> toJson() => {
    'mining_time': miningTime,
    'results': results
        ?.map((product) => product.toJson())
        .toList(growable: false),
    'fluid_amount': fluidAmount,
    'required_fluid': requiredFluid,
    'count': count,
  };
}

class ItemToPlaceJson implements JsonObject {
  final String item;
  final int count;

  ItemToPlaceJson.fromJson(Map json)
    : item = json['item'],
      count = json['count'];

  @override
  Map<String, dynamic> toJson() => {'item': item, 'count': count};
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
