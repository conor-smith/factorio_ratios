part of 'data_dump.dart';

class RecipeJson extends PrototypeWithIconJson {
  final List<String>? categories;

  final List<IngredientJson>? ingredients;
  final List<ProductJson>? results;

  final String? mainProduct;

  final double? energyRequired;
  final double? emissionsMultiplier;
  final double? maximumProductivity;

  final bool? enabled;
  final bool? hideFromStats;
  final bool? allowDecomposition;
  final bool? allowAsIntermediate;

  final List<SurfaceConditionJson>? surfaceConditions;

  final bool? allowConsumption;
  final bool? allowSpeed;
  final bool? allowProductivity;
  final bool? allowPollution;
  final bool? allowQuality;

  final List<String>? allowedModuleCategories;

  final bool? canSetQuality;

  RecipeJson.fromJson(super.json)
    : categories = _deserialiseStringList(json['categories']),
      ingredients = _deserialiseOrNullObjectList(
        json['ingredients'],
        IngredientJson.fromJson,
      ),
      results = _deserialiseOrNullObjectList(
        json['results'],
        ProductJson.fromJson,
      ),
      mainProduct = json['main_product'],
      energyRequired = json['energy_required']?.toDouble(),
      emissionsMultiplier = json['emissions_multiplier']?.toDouble(),
      maximumProductivity = json['maximum_productivity']?.toDouble(),
      enabled = json['enabled'],
      hideFromStats = json['hide_from_stats'],
      allowDecomposition = json['allow_decomposition'],
      allowAsIntermediate = json['allow_as_intermediate'],
      surfaceConditions = _deserialiseOrNullObjectList(
        json['surface_conditions'],
        SurfaceConditionJson.fromJson,
      ),
      allowConsumption = json['allow_consumption'],
      allowSpeed = json['allow_speed'],
      allowProductivity = json['allow_productivity'],
      allowPollution = json['allow_pollution'],
      allowQuality = json['allow_quality'],
      allowedModuleCategories = _deserialiseStringList(
        json['allowed_module_categories'],
      ),
      canSetQuality = json['can_set_quality'],
      super.fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'categories': categories,
      'ingredients': ingredients
          ?.map((ingredient) => ingredient.toJson())
          .toList(growable: false),
      'results': results
          ?.map((product) => product.toJson())
          .toList(growable: false),
      'main_product': mainProduct,
      'energy_required': energyRequired,
      'emissions_multiplier': emissionsMultiplier,
      'maximum_productivity': maximumProductivity,
      'enabled': enabled,
      'hide_from_stats': hideFromStats,
      'allow_decomposition': allowDecomposition,
      'allow_as_intermediate': allowAsIntermediate,
      'surface_conditions': surfaceConditions
          ?.map((sc) => sc.toJson())
          .toList(growable: false),
      'allow_consumption': allowConsumption,
      'allow_speed': allowSpeed,
      'allow_productivity': allowProductivity,
      'allow_pollution': allowPollution,
      'allow_quality': allowQuality,
      'allowed_module_categories': allowedModuleCategories,
      'can_set_quality': canSetQuality,
    });
}

abstract class IngredientJson implements JsonObject {
  final String type;
  final String name;
  final double amount;
  final double? ignoredByStats;

  IngredientJson._fromJson(Map json)
    : type = json['type'],
      name = json['name'],
      amount = json['amount'].toDouble(),
      ignoredByStats = json['ignored_by_stats']?.toDouble();

  factory IngredientJson.fromJson(Map json) => switch (json['type']) {
    'item' => ItemIngredientJson.fromJson(json),
    _ => FluidIngredientJson.fromJson(json),
  };

  Map<String, dynamic> _toJson() => {
    'type': type,
    'name': name,
    'amount': amount,
    'ignored_by_stats': ignoredByStats,
  };
}

class ItemIngredientJson extends IngredientJson {
  final String? qualityMin;
  final String? qualityMax;
  final int? qualityChange;
  final double? spoilWeight;

  ItemIngredientJson.fromJson(super.json)
    : qualityMin = json['quality_min'],
      qualityMax = json['quality_max'],
      qualityChange = json['quality_change'],
      spoilWeight = json['spoil_weight']?.toDouble(),
      super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'quality_min': qualityMin,
      'quality_max': qualityMax,
      'quality_change': qualityChange,
      'spoil_weight': spoilWeight,
    });
}

class FluidIngredientJson extends IngredientJson {
  final double? temperature;
  final double? minimumTemperature;
  final double? maximumTemperature;

  FluidIngredientJson.fromJson(super.json)
    : temperature = json['temperature'],
      minimumTemperature = json['minimum_temperature'],
      maximumTemperature = json['maximum_temperature'],
      super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'temperature': temperature,
      'minimum_temperature': minimumTemperature,
      'maximum_temperature': maximumTemperature,
    });
}

abstract class ProductJson implements JsonObject {
  final String type;
  final String name;

  final double? amount;
  final double? amountMin;
  final double? amountMax;

  final double? ignoredByStats;
  final double? ignoredByProductivity;

  final double? independentProbability;
  final SharedProbabilityDefinitionJson? sharedProbability;

  ProductJson._({
    required this.type,
    required this.name,
    this.amount,
    this.amountMin,
    this.amountMax,
    this.ignoredByStats,
    this.ignoredByProductivity,
    this.independentProbability,
    this.sharedProbability,
  });

  ProductJson._fromJson(Map json)
    : type = json['type'],
      name = json['name'],
      amount = json['amount']?.toDouble(),
      amountMin = json['amount_min'],
      amountMax = json['amount_max'],
      ignoredByStats = json['ignored_by_stats']?.toDouble(),
      ignoredByProductivity = json['ignored_by_productivity']?.toDouble(),
      independentProbability = json['independent_probability']?.toDouble(),
      sharedProbability = _deserialiseOrNullObject(
        json['shared_probability'],
        SharedProbabilityDefinitionJson.fromJson,
      );

  factory ProductJson.fromJson(Map json) => switch (json['type']) {
    'item' => ItemProductJson.fromJson(json),
    _ => FluidProductJson.fromJson(json),
  };

  Map<String, dynamic> _toJson() => {
    'type': type,
    'name': name,
    'amount': amount,
    'amount_min': amountMin,
    'amount_max': amountMax,
    'ignored_by_stats': ignoredByStats,
    'ignored_by_productivity': ignoredByProductivity,
    'independent_probability': independentProbability,
    'shared_probability': sharedProbability?.toJson(),
  };
}

class ItemProductJson extends ProductJson {
  final double? extraCountFraction;

  final double? percentSpoiled;
  final bool? alwaysFresh;
  final bool? resetFreshnessOnCraft;

  final String? qualityMin;
  final String? qualityMax;
  final int? qualityChange;
  final bool? affectedByQuality;

  ItemProductJson({
    required super.name,
    super.amount,
    super.amountMin,
    super.amountMax,
    super.ignoredByStats,
    super.ignoredByProductivity,
    super.independentProbability,
    super.sharedProbability,
    this.extraCountFraction,
    this.percentSpoiled,
    this.alwaysFresh,
    this.resetFreshnessOnCraft,
    this.qualityMin,
    this.qualityMax,
    this.qualityChange,
    this.affectedByQuality,
  }) : super._(type: 'item');

  ItemProductJson.fromJson(super.json)
    : extraCountFraction = json['extra_count_fraction']?.toDouble(),
      percentSpoiled = json['percent_spoiled']?.toDouble(),
      alwaysFresh = json['always_fresh'],
      resetFreshnessOnCraft = json['reset_freshness_on_craft'],
      qualityMin = json['quality_min'],
      qualityMax = json['quality_max'],
      qualityChange = json['quality_change'],
      affectedByQuality = json['affected_by_quality'],
      super._fromJson();

  @override
  Map<String, dynamic> toJson() => super._toJson()
    ..addAll({
      'extra_count_fraction': extraCountFraction,
      'percent_spoiled': percentSpoiled,
      'always_fresh': alwaysFresh,
      'reset_freshness_on_craft': resetFreshnessOnCraft,
      'quality_min': qualityMin,
      'quality_max': qualityMax,
      'quality_change': qualityChange,
      'affected_by_quality': affectedByQuality,
    });
}

class FluidProductJson extends ProductJson {
  final double? temperature;

  FluidProductJson.fromJson(super.json)
    : temperature = json['temperature']?.toDouble(),
      super._fromJson();

  @override
  Map<String, dynamic> toJson() =>
      super._toJson()..addAll({'temperature': temperature});
}

class SharedProbabilityDefinitionJson {
  final double min;
  final double max;

  const SharedProbabilityDefinitionJson(this.min, this.max);

  SharedProbabilityDefinitionJson.fromJson(Map json)
    : min = json['min'].toDouble(),
      max = json['max'].toDouble();

  Map<String, dynamic> toJson() => {'min': min, 'max': max};
}

class SurfaceConditionJson implements JsonObject {
  final String property;
  final double? min;
  final double? max;

  SurfaceConditionJson.fromJson(Map json)
    : property = json['property'],
      min = json['min']?.toDouble(),
      max = json['max']?.toDouble();

  @override
  Map<String, dynamic> toJson() => {
    'property': property,
    'min': min,
    'max': max,
  };
}
