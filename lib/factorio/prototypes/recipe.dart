part of 'prototypes.dart';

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

  bool get canSetQuality => _json.canSetQuality ?? true;

  // Calculated fields
  final List<Ingredient> ingredients;
  final List<Product> results;

  final List<SurfaceCondition>? surfaceConditions;

  // Late fields
  Craftable? get mainProduct => _mainProduct;

  List<String> get allowedModuleCategories => _allowedModuleCategories;

  bool get enabled => _enabled;

  late final Craftable? _mainProduct;

  late final List<String> _allowedModuleCategories;

  late final bool _enabled;

  Recipe.fromJsonObject(RecipeJson super.json)
    : _json = json,
      ingredients = List.unmodifiableOf(
        (json.ingredients ?? const []).map(
          (iJson) => Ingredient.fromJsonObject(iJson),
        ),
      ),
      results = List.unmodifiable(
        (json.results ?? const []).map(
          (pJson) => Product.fromJsonObject(pJson),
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
}

abstract class Ingredient {
  IngredientJson get _json;
  Craftable get item;

  // Delegated fields
  String get type => _json.type;
  String get name => _json.name;
  double get amount => _json.amount;
  double get ignoredByStats => _json.ignoredByStats ?? 0;

  Ingredient();

  factory Ingredient.fromJsonObject(IngredientJson json) => switch (json.type) {
    'item' => ItemIngredient.fromJsonObject(json as ItemIngredientJson),
    _ => FluidIngredient.fromJsonObject(json as FluidIngredientJson),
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
  Item get item => _item;

  Quality? get qualityMin => _qualityMin;
  Quality? get qualityMax => _qualityMax;

  late final Item _item;

  late final Quality? _qualityMin;
  late final Quality? _qualityMax;

  ItemIngredient.fromJsonObject(this._json);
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
  Fluid get item => _item;

  late final Fluid _item;

  FluidIngredient.fromJsonObject(this._json);
}

abstract class Product {
  ProductJson get _json;
  Craftable get item;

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

  Product();

  factory Product.fromJsonObject(ProductJson json) => switch (json.type) {
    'item' => ItemProduct.fromJsonObject(json as ItemProductJson),
    _ => FluidProduct.fromJsonObject(json as FluidProductJson),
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
  Item get item => _item;

  Quality? get qualityMin => _qualityMin;
  Quality? get qualityMax => _qualityMax;

  late final Item _item;

  late final Quality? _qualityMin;
  late final Quality? _qualityMax;

  ItemProduct.fromJsonObject(this._json);
}

class FluidProduct extends Product {
  @override
  final FluidProductJson _json;

  // Delegated fields
  double get temperature => _json.temperature ?? item.defaultTemperature;

  // Late fields
  @override
  Fluid get item => _item;

  late final Fluid _item;

  FluidProduct.fromJsonObject(this._json);
}

class SurfaceCondition {
  final SurfaceConditionJson _json;

  // Delegated fields
  String get property => _json.property;
  double get min => _json.min ?? double.negativeInfinity;
  double get max => _json.max ?? double.infinity;

  SurfaceCondition.fromJsonObject(this._json);
}
