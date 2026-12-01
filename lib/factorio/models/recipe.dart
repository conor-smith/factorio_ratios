part of 'models.dart';

typedef SharedProbabilityDefinition = SharedProbabilityDefinitionJson;

class Recipe extends PrototypeWithIcon {
  @override
  final RecipeJson _json;

  // Delegated fields
  @override
  String get order => _json.order ?? mainProduct?.order ?? '';

  @override
  List<IconData> get icons =>
      _json.hasIcon ? super.icons : mainProduct?.icons ?? super.icons;

  List<String> get categories => _json.categories ?? const ['crafting'];

  double get energyRequired => _json.energyRequired ?? 0.5;
  double get emissionsMultiplier => _json.emissionsMultiplier ?? 1;
  double get maximumProductivity => _json.maximumProductivity ?? 3;

  bool get hideFromStats => _json.hideFromStats ?? false;

  bool get allowConsumption => _json.allowConsumption ?? true;
  bool get allowSpeed => _json.allowSpeed ?? true;
  bool get allowProductivity => _json.allowProductivity ?? false;
  bool get allowPollution => _json.allowPollution ?? true;
  bool get allowQuality => _json.allowQuality ?? true;

  List<String> get allowedModuleCategories =>
      _json.allowedModuleCategories ?? _database.allModuleCategories;

  bool get canSetQuality => _json.canSetQuality ?? true;

  // Calculated fields
  final List<Ingredient> ingredients;
  final List<Product> results;

  final List<SurfaceCondition>? surfaceConditions;

  // Late fields
  late final UsableInRecipes? mainProduct;

  late final bool enabled;

  Recipe.fromJsonObject(super.database, RecipeJson super.json)
    : _json = json,
      ingredients = List.unmodifiableOf(
        (json.ingredients ?? const []).map(
          (iJson) => Ingredient.fromJsonObject(database, iJson),
        ),
      ),
      results = List.unmodifiable(
        (json.results ?? const []).map(
          (pJson) => Product.fromJsonObject(database, pJson),
        ),
      ),
      surfaceConditions = json.surfaceConditions != null
          ? List.unmodifiableOf(
              json.surfaceConditions!.map(
                (scJson) => SurfaceCondition.fromJsonObject(scJson),
              ),
            )
          : null,
      super.fromJsonObject();

  @override
  ItemSubgroup? _determineSubgroup() {
    if (_json.subgroup == null) {
      return mainProduct?.subgroup ?? super._determineSubgroup();
    } else {
      return super._determineSubgroup();
    }
  }
}

abstract class Ingredient {
  final Database _database;

  IngredientJson get _json;
  UsableInRecipes get item;

  // Delegated fields
  String get type => _json.type;
  String get name => _json.name;
  double get amount => _json.amount;
  double get ignoredByStats => _json.ignoredByStats ?? 0;

  Ingredient._fromJsonObject(this._database);

  factory Ingredient.fromJsonObject(Database database, IngredientJson json) =>
      switch (json.type) {
        'item' => ItemIngredient.fromJsonObject(
          database,
          json as ItemIngredientJson,
        ),
        _ => FluidIngredient.fromJsonObject(
          database,
          json as FluidIngredientJson,
        ),
      };
}

class ItemIngredient extends Ingredient {
  @override
  final ItemIngredientJson _json;

  // Delegated fields
  int get qualityChange => _json.qualityChange ?? 0;
  double get spoilWeight => _json.spoilWeight ?? 1;

  // Late fields
  @override
  late final Item item;

  late final Quality? qualityMin;
  late final Quality? qualityMax;

  ItemIngredient.fromJsonObject(super.database, this._json)
    : super._fromJsonObject();
}

class FluidIngredient extends Ingredient {
  @override
  final FluidIngredientJson _json;

  // Delegated fields
  double get minimumTemperature =>
      _json.minimumTemperature ?? _json.temperature ?? item.defaultTemperature;
  double get maximumTemperature =>
      _json.maximumTemperature ?? _json.temperature ?? item.maxTemperature;

  // Late fields
  @override
  late final Fluid item;

  FluidIngredient.fromJsonObject(super.database, this._json)
    : super._fromJsonObject();
}

abstract class Product {
  final Database _database;

  ProductJson get _json;
  UsableInRecipes get item;

  // Delegated fields
  String get type => _json.type;
  String get name => _json.name;

  double? get amount => _json.amount;
  double get amountMin => _json.amountMin ?? _json.amount!;
  double get amountMax => _json.amountMax ?? _json.amount!;

  double get ignoredByStats => _json.ignoredByStats ?? 0;
  double get ignoredByProductivity =>
      _json.ignoredByProductivity ?? ignoredByStats;

  double get independentProbability => _json.independentProbability ?? 1;
  SharedProbabilityDefinition get sharedProbability =>
      _json.sharedProbability ?? const SharedProbabilityDefinition(0, 1);

  Product._fromJsonObject(this._database);

  factory Product.fromJsonObject(Database database, ProductJson json) =>
      switch (json.type) {
        'item' => ItemProduct.fromJsonObject(database, json as ItemProductJson),
        _ => FluidProduct.fromJsonObject(database, json as FluidProductJson),
      };
}

class ItemProduct extends Product {
  @override
  final ItemProductJson _json;

  // Delegated fields
  double get extraCountFraction => _json.extraCountFraction ?? 0;

  double get percentSpoiled => _json.percentSpoiled ?? 0;
  bool get alwaysFresh => _json.alwaysFresh ?? false;
  bool get resetFreshnessOnCraft => _json.resetFreshnessOnCraft ?? false;

  int get qualityChange => _json.qualityChange ?? 0;
  bool get affectedByQuality => _json.affectedByQuality ?? true;

  // Late fields
  @override
  late final Item item;

  late final Quality? qualityMin;
  late final Quality? qualityMax;

  ItemProduct.fromJsonObject(super.database, this._json)
    : super._fromJsonObject();
}

class FluidProduct extends Product {
  @override
  final FluidProductJson _json;

  // Delegated fields
  double get temperature => _json.temperature ?? item.defaultTemperature;

  // Late fields
  @override
  late final Fluid item;

  FluidProduct.fromJsonObject(super.database, this._json)
    : super._fromJsonObject();
}

class SurfaceCondition {
  final SurfaceConditionJson _json;

  // Delegated fields
  String get property => _json.property;
  double get min => _json.min ?? double.negativeInfinity;
  double get max => _json.max ?? double.infinity;

  SurfaceCondition.fromJsonObject(this._json);
}
