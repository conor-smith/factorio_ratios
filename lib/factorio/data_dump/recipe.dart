part of 'data_dump.dart';

class Recipe extends PrototypeWithIcon {
  // Json fields
  final List<String> categories;

  final double energyRequired;
  final double emissionsMultiplier;
  final double maximumProductivity;

  final bool enabled;
  final bool hideFromStats;

  final List<SurfaceCondition>? surfaceConditions;

  final bool allowConsumption;
  final bool allowSpeed;
  final bool allowProductivity;
  final bool allowPollution;
  final bool allowQuality;

  final bool canSetQuality;

  // Hidden json fields
  final List<_JsonRecipeIngredient> _jsonIngredients;
  final List<_JsonRecipeProduct> _jsonResults;

  final List<String>? _jsonAllowedModuleCategories;

  final String? _jsonMainProduct;

  // Late fields
  late final Item? mainProduct = _getMainProduct();

  late final List<RecipeIngredient> ingredients = _getIngredients();
  late final List<RecipeProduct> results = _getResults();

  late final Set<String> allowedModuleCategories =
      _getAllowedModuleCategories();

  late final List<CraftingMachine> craftingMachines = _getCraftingMachines();

  // Fields overridden by main product if null or empty in json
  @override
  String get order => super.order == '' && mainProduct != null
      ? mainProduct!.order
      : super.order;
  @override
  ItemSubgroup? get subgroup => super.subgroup ?? mainProduct?.subgroup;
  @override
  dynamic get localisedName =>
      super.localisedName ?? mainProduct?.localisedName;
  @override
  Icon? get icon => super.icon ?? mainProduct?.icon;

  Recipe._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.jsonSubgroup,
    required super.localisedName,
    required super.icon,
    required List<String>? categories,
    required Iterable<_JsonRecipeIngredient> jsonIngredients,
    required Iterable<_JsonRecipeProduct> jsonResults,
    required this._jsonMainProduct,
    required double? energyRequired,
    required double? emissionsMultiplier,
    required double? maximumProductivity,
    required bool? enabled,
    required bool? hideFromStats,
    required Iterable<SurfaceCondition>? surfaceConditions,
    required bool? allowConsumption,
    required bool? allowSpeed,
    required bool? allowProductivity,
    required bool? allowPollution,
    required bool? allowQuality,
    required Iterable<String>? jsonAllowedModuleCategories,
    required bool? canSetQuality,
  }) : categories = _unmodifiableOrNullList(categories) ?? const ['crafting'],
       _jsonIngredients = List.unmodifiableOf(jsonIngredients),
       _jsonResults = List.unmodifiableOf(jsonResults),
       energyRequired = energyRequired ?? 0.5,
       emissionsMultiplier = emissionsMultiplier ?? 1,
       maximumProductivity = maximumProductivity ?? 3,
       enabled = enabled ?? true,
       hideFromStats = hideFromStats ?? false,
       surfaceConditions = _unmodifiableOrNullList(surfaceConditions),
       allowConsumption = allowConsumption ?? true,
       allowSpeed = allowSpeed ?? true,
       allowProductivity = allowProductivity ?? false,
       allowPollution = allowPollution ?? true,
       allowQuality = allowQuality ?? true,
       _jsonAllowedModuleCategories = _unmodifiableOrNullList(
         jsonAllowedModuleCategories,
       ),
       canSetQuality = canSetQuality ?? true,
       super._();

  factory Recipe.fromJson(Database database, Map json) {
    // Empty ingredients are serialised as "{}" in json rather than null or "[]"
    // As such, a factory method is needed
    late Iterable<_JsonRecipeIngredient> ingredients;
    var rawIngredients = json['ingredients'];
    if (rawIngredients is List) {
      ingredients = rawIngredients.map(
        (ingredientJson) => _JsonRecipeIngredient.fromJson(ingredientJson),
      );
    } else {
      ingredients = const [];
    }

    late Iterable<_JsonRecipeProduct> results;
    var rawResults = json['results'];
    if (rawResults is List) {
      results = rawResults.map(
        (resultJson) => _JsonRecipeProduct.fromJson(resultJson),
      );
    } else {
      results = const [];
    }

    Iterable<SurfaceCondition>? surfaceConditions =
        (json['surface_conditions'] as List?)?.cast<Map>().map(
          (scJson) => SurfaceCondition.fromJson(scJson),
        );

    return Recipe._(
      database: database,
      name: json['name'],
      type: json['type'],
      order: json['order'],
      jsonSubgroup: json['subgroup'],
      localisedName: json['localised_name'],
      icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
      jsonMainProduct: json['main_product'],
      categories: json['categories']?.cast<String>(),
      energyRequired: json['energy_required']?.toDouble(),
      maximumProductivity: json['maximum_productivity']?.toDouble(),
      emissionsMultiplier: json['emissions_multiplier']?.toDouble(),
      enabled: json['enabled'],
      allowConsumption: json['allow_consumption'],
      allowSpeed: json['allow_speed'],
      allowProductivity: json['allow_productivity'],
      allowPollution: json['allow_pollution'],
      allowQuality: json['allow_quality'],
      canSetQuality: json['can_set_quality'],
      jsonIngredients: ingredients,
      jsonResults: results,
      surfaceConditions: surfaceConditions,
      hideFromStats: json['hide_from_stats'],
      jsonAllowedModuleCategories: json['allowed_module_categories'],
    );
  }

  List<RecipeIngredient> _getIngredients() => List.unmodifiableOf(
    _jsonIngredients.map((json) => RecipeIngredient._(_database, json)),
  );
  List<RecipeProduct> _getResults() => List.unmodifiableOf(
    _jsonResults.map((json) => RecipeProduct._(_database, json)),
  );

  Set<String> _getAllowedModuleCategories() =>
      _jsonAllowedModuleCategories != null
      ? Set.unmodifiable(_jsonAllowedModuleCategories)
      : _database.allModuleCategories;

  Item? _getMainProduct() {
    if (_jsonMainProduct != null) {
      return _database.getItem(_jsonMainProduct)!;
    } else if (results.length == 1) {
      return results.first.item;
    } else {
      return null;
    }
  }

  List<CraftingMachine> _getCraftingMachines() => List.unmodifiableOf(
    categories
        .expand(
          (category) =>
              _database.craftingCategoriesToMachines[category] ??
              const <CraftingMachine>[],
        )
        .toSet(),
  );
}

abstract class _JsonRecipeIngredient {
  // Json fields
  final String name;
  final String type;
  final double amount;
  final double ignoredByStats;

  _JsonRecipeIngredient._({
    required this.name,
    required this.type,
    required this.amount,
    required double? ignoredByStats,
  }) : ignoredByStats = ignoredByStats ?? 0;

  factory _JsonRecipeIngredient.fromJson(Map json) => switch (json['type']) {
    'item' => _JsonRecipeItemIngredient.fromJson(json),
    'fluid' => _JsonRecipeFluidIngredient.fromJson(json),
    _ => throw FactorioException(
      'Unrecognised ingredient type: ${json['type']}',
    ),
  };
}

class _JsonRecipeItemIngredient extends _JsonRecipeIngredient {
  // Json fields
  final String? qualityMin;
  final String? qualityMax;
  final int qualityChange;
  final double spoilWeight;

  _JsonRecipeItemIngredient._({
    required super.name,
    required super.type,
    required super.amount,
    required super.ignoredByStats,
    required this.qualityMin,
    required this.qualityMax,
    required int? qualityChange,
    required double? spoilWeight,
  }) : qualityChange = qualityChange ?? 0,
       spoilWeight = spoilWeight ?? 1,
       super._();

  _JsonRecipeItemIngredient.fromJson(Map json)
    : this._(
        name: json['name'],
        type: json['type'],
        amount: json['amount'].toDouble(),
        ignoredByStats: json['ignored_by_stats']?.toDouble(),
        qualityMin: json['quality_min'],
        qualityMax: json['quality_max'],
        qualityChange: json['quality_change'],
        spoilWeight: json['spoil_weight']?.toDouble(),
      );
}

class _JsonRecipeFluidIngredient extends _JsonRecipeIngredient {
  // Json fields
  final double? temperature;
  final double? minimumTemperature;
  final double? maximumTemperature;

  _JsonRecipeFluidIngredient._({
    required super.name,
    required super.type,
    required super.amount,
    required super.ignoredByStats,
    required this.temperature,
    required this.minimumTemperature,
    required this.maximumTemperature,
  }) : super._();

  _JsonRecipeFluidIngredient.fromJson(Map json)
    : this._(
        name: json['name'],
        type: json['type'],
        amount: json['amount'].toDouble(),
        ignoredByStats: json['ignored_by_stats']?.toDouble(),
        temperature: json['temperature']?.toDouble(),
        minimumTemperature: json['minimum_temperature']?.toDouble(),
        maximumTemperature: json['maximum_temperature']?.toDouble(),
      );
}

abstract class _JsonRecipeProduct {
  // Json fields
  final String name;
  final String type;

  final double? amount;
  final double? amountMin;
  final double? amountMax;

  final double ignoredByStats;
  final double ignoredByProductivity;

  final double independentProbability;
  final SharedProbability sharedProbability;

  _JsonRecipeProduct._({
    required this.name,
    required this.type,
    required this.amount,
    required this.amountMin,
    required this.amountMax,
    required double? ignoredByStats,
    required double? ignoredByProductivity,
    required double? independentProbability,
    required SharedProbability? sharedProbability,
  }) : ignoredByStats = ignoredByStats ?? 0,
       ignoredByProductivity = ignoredByProductivity ?? ignoredByStats ?? 0,
       independentProbability = independentProbability ?? 1,
       sharedProbability =
           sharedProbability ?? const SharedProbability._(min: 0, max: 1);

  factory _JsonRecipeProduct.fromJson(Map json) => switch (json['type']) {
    'item' => _JsonRecipeItemProduct.fromJson(json),
    'fluid' => _JsonRecipeFluidProduct.fromJson(json),
    _ => throw FactorioException('Unrecognised product type: ${json['type']}'),
  };
}

class _JsonRecipeItemProduct extends _JsonRecipeProduct {
  // Json fields
  final double extraCountFraction;
  final double percentSpoiled;
  final bool alwaysFresh;
  final bool resetFreshnessOnCraft;

  final String? qualityMin;
  final String? qualityMax;
  final int qualityChange;
  final bool affectedByQuality;

  _JsonRecipeItemProduct._({
    required super.name,
    required super.type,
    required super.amount,
    required super.amountMin,
    required super.amountMax,
    required super.ignoredByStats,
    required super.ignoredByProductivity,
    required super.independentProbability,
    required super.sharedProbability,
    required double? extraCountFraction,
    required double? percentSpoiled,
    required bool? alwaysFresh,
    required bool? resetFreshnessOnCraft,
    required this.qualityMin,
    required this.qualityMax,
    required int? qualityChange,
    required bool? affectedByQuality,
  }) : extraCountFraction = extraCountFraction ?? 0,
       percentSpoiled = percentSpoiled ?? 0,
       alwaysFresh = alwaysFresh ?? false,
       resetFreshnessOnCraft = resetFreshnessOnCraft ?? false,
       qualityChange = qualityChange ?? 0,
       affectedByQuality = affectedByQuality ?? true,
       super._();

  _JsonRecipeItemProduct.fromJson(Map json)
    : this._(
        name: json['name'],
        type: json['type'],
        amount: json['amount']?.toDouble(),
        amountMin: json['amount_min']?.toDouble(),
        amountMax: json['amount_max']?.toDouble(),
        ignoredByStats: json['ignored_by_stats']?.toDouble(),
        ignoredByProductivity: json['ignored_by_productivity']?.toDouble(),
        independentProbability: json['independent_probability']?.toDouble(),
        sharedProbability: json['shared_probability'] != null
            ? SharedProbability.fromJson(json['shared_probability'])
            : null,
        extraCountFraction: json['extra_count_fraction']?.toDouble(),
        percentSpoiled: json['percent_spoiled']?.toDouble(),
        alwaysFresh: json['always_fresh'],
        resetFreshnessOnCraft: json['reset_freshness_on_craft'],
        qualityMin: json['quality_min'],
        qualityMax: json['quality_max'],
        qualityChange: json['quality_change'],
        affectedByQuality: json['affected_by_quality'],
      );
}

class _JsonRecipeFluidProduct extends _JsonRecipeProduct {
  // Json fields
  final double? temperature;

  _JsonRecipeFluidProduct._({
    required super.name,
    required super.type,
    required super.amount,
    required super.amountMin,
    required super.amountMax,
    required super.ignoredByStats,
    required super.ignoredByProductivity,
    required super.independentProbability,
    required super.sharedProbability,
    required this.temperature,
  }) : super._();

  _JsonRecipeFluidProduct.fromJson(Map json)
    : this._(
        name: json['name'],
        type: json['type'],
        amount: json['amount']?.toDouble(),
        amountMin: json['amount_min']?.toDouble(),
        amountMax: json['amount_max']?.toDouble(),
        ignoredByStats: json['ignored_by_stats']?.toDouble(),
        ignoredByProductivity: json['ignored_by_productivity']?.toDouble(),
        independentProbability: json['independent_probability']?.toDouble(),
        sharedProbability: json['shared_probability'] != null
            ? SharedProbability.fromJson(json['shared_probability'])
            : null,
        temperature: json['temperature']?.toDouble(),
      );
}

class SharedProbability {
  // Json fields
  final double min;
  final double max;

  const SharedProbability._({required this.min, required this.max});

  factory SharedProbability.fromJson(Map json) => SharedProbability._(
    min: json['min'].toDouble(),
    max: json['max'].toDouble(),
  );
}

class SurfaceCondition {
  // Json fields
  final String property;
  final double min;
  final double max;

  SurfaceCondition._({
    required this.property,
    required double? min,
    required double? max,
  }) : min = min ?? double.negativeInfinity,
       max = max ?? double.infinity;

  factory SurfaceCondition.fromJson(Map json) => SurfaceCondition._(
    property: json['property'],
    min: json['min']?.toDouble(),
    max: json['max']?.toDouble(),
  );
}

abstract class RecipeIngredient {
  Item get item;
  _JsonRecipeIngredient get _json;

  String get type => _json.type;
  double get amount => _json.amount;
  double get ignoredByStats => _json.ignoredByStats;

  const RecipeIngredient();

  factory RecipeIngredient._(Database database, _JsonRecipeIngredient json) =>
      switch (json.type) {
        'item' => RecipeItemIngredient._(
          database,
          json as _JsonRecipeItemIngredient,
        ),
        _ => RecipeFluidIngredient._(
          database,
          json as _JsonRecipeFluidIngredient,
        ),
      };
}

class RecipeItemIngredient extends RecipeIngredient {
  @override
  final SolidItem item;
  @override
  final _JsonRecipeItemIngredient _json;

  final Quality? qualityMin;
  final Quality? qualityMax;

  int get qualityChange => _json.qualityChange;
  double get spoilWeight => _json.spoilWeight;

  RecipeItemIngredient._(Database database, this._json)
    : item = database.solidItems[_json.name]!,
      qualityMin = database.qualities[_json.qualityMin],
      qualityMax = database.qualities[_json.qualityMax];
}

class RecipeFluidIngredient extends RecipeIngredient {
  @override
  final Fluid item;
  @override
  final _JsonRecipeFluidIngredient _json;

  double? get temperature => _json.temperature;
  double? get minimumTemperature => _json.minimumTemperature;
  double? get maximumTemperature => _json.maximumTemperature;

  RecipeFluidIngredient._(Database database, this._json)
    : item = database.fluids[_json.name]!;
}

abstract class RecipeProduct {
  Item get item;
  _JsonRecipeProduct get _json;

  String get type => _json.type;

  double? get amount => _json.amount;
  double? get amountMin => _json.amountMin;
  double? get amountMax => _json.amountMax;

  double get ignoredByStats => _json.ignoredByStats;
  double get ignoredByProductivity => _json.ignoredByProductivity;

  double get independentProbability => _json.independentProbability;
  SharedProbability get sharedProbability => _json.sharedProbability;

  const RecipeProduct();

  factory RecipeProduct._(Database database, _JsonRecipeProduct json) =>
      switch (json.type) {
        'item' => RecipeItemProduct._(database, json as _JsonRecipeItemProduct),
        _ => RecipeFluidProduct._(database, json as _JsonRecipeFluidProduct),
      };
}

class RecipeItemProduct extends RecipeProduct {
  @override
  final SolidItem item;
  @override
  final _JsonRecipeItemProduct _json;

  final Quality? qualityMin;
  final Quality? qualityMax;

  double get extraCountFraction => _json.extraCountFraction;
  double get percentSpoiled => _json.percentSpoiled;
  bool get alwaysFresh => _json.alwaysFresh;
  bool get resetFreshnessOnCraft => _json.resetFreshnessOnCraft;

  int get qualityChange => _json.qualityChange;
  bool get affectedByQuality => _json.affectedByQuality;

  RecipeItemProduct._(Database database, this._json)
    : item = database.solidItems[_json.name]!,
      qualityMin = database.qualities[_json.qualityMin],
      qualityMax = database.qualities[_json.qualityMax];
}

class RecipeFluidProduct extends RecipeProduct {
  @override
  final Fluid item;
  @override
  final _JsonRecipeFluidProduct _json;

  final double temperature;

  RecipeFluidProduct._allFields(this.item, this._json, this.temperature);

  factory RecipeFluidProduct._(
    Database database,
    _JsonRecipeFluidProduct json,
  ) {
    Fluid fluid = database.fluids[json.name]!;

    return RecipeFluidProduct._allFields(
      fluid,
      json,
      json.temperature ?? fluid.defaultTemperature,
    );
  }
}
