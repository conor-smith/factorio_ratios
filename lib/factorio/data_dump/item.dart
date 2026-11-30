part of 'data_dump.dart';

class ItemJson extends PrototypeWithIconJson {
  final int stackSize;

  final String? placeResult;

  final List<String>? fuelCategories;

  final String? burntResult;

  final String? spoilResult;
  final String? spoilQualityMin;
  final String? spoilQualityMax;
  final int? spoilQualityChange;

  final String? plantResult;

  final int? spoilTicks;
  final bool? qualityAffectsSpoilTicks;

  final String? fuelValue;

  final double? weight;
  final double? ingredientToWeightCoefficient;

  final List<ItemProductJson>? rocketLaunchProducts;

  ItemJson._fromJson(super.json)
    : stackSize = json['stack_size'],
      placeResult = json['place_result'],
      fuelCategories = _deserialiseStringList(json['fuel_categories']),
      burntResult = json['burnt_result'],
      spoilResult = json['spoil_result'],
      spoilQualityMin = json['spoil_quality_min'],
      spoilQualityMax = json['spoil_quality_max'],
      spoilQualityChange = json['spoil_quality_change'],
      plantResult = json['plant_result'],
      spoilTicks = json['spoil_ticks'],
      qualityAffectsSpoilTicks = json['quality_affects_spoil_ticks'],
      fuelValue = json['fuel_value'],
      weight = json['weight']?.toDouble(),
      ingredientToWeightCoefficient = json['ingredient_to_weight_coefficient'],
      rocketLaunchProducts = _deserialiseOrNullObjectList(
        json['rocket_launch_products'],
        ItemProductJson.fromJson,
      ),
      super.fromJson();

  factory ItemJson.fromJson(Map json) => switch (json['type']) {
    'module' => ModuleJson.fromJson(json),
    _ => ItemJson._fromJson(json),
  };
}
