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

  final List<String>? flags;

  final int? spoilTicks;
  final bool? qualityAffectsSpoilTicks;

  final String? fuelValue;
  final double? fuelEmissionsMultiplier;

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
      flags = _deserialiseStringList(json['flags']),
      spoilTicks = json['spoil_ticks'],
      qualityAffectsSpoilTicks = json['quality_affects_spoil_ticks'],
      fuelValue = json['fuel_value'],
      fuelEmissionsMultiplier = json['fuel_emissions_multiplier'],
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

  @override
  Map<String, dynamic> _toJson() => super._toJson()
    ..addAll({
      'stack_size': stackSize,
      'place_result': placeResult,
      'fuel_categories': fuelCategories,
      'burnt_result': burntResult,
      'spoil_result': spoilResult,
      'spoil_quality_min': spoilQualityMin,
      'spoil_quality_max': spoilQualityMax,
      'spoil_quality_change': spoilQualityChange,
      'plant_result': plantResult,
      'flags': flags,
      'spoil_ticks': spoilTicks,
      'quality_affects_spoil_ticks': qualityAffectsSpoilTicks,
      'fuel_value': fuelValue,
      'fuel_emissions_multiplier': fuelEmissionsMultiplier,
      'weight': weight,
      'ingredient_to_weight_coefficient': ingredientToWeightCoefficient,
      'rocket_launch_products': rocketLaunchProducts
          ?.map((product) => product.toJson())
          .toList(growable: false),
    });

  @override
  Map<String, dynamic> toJson() => _toJson();
}
