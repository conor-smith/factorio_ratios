part of 'prototypes.dart';

typedef SharedProbabilityDefinition = SharedProbabilityDefinitionJson;

class Recipe extends PrototypeWithIcon {
  @override
  final RecipeJson _json;

  // Fields that may be delegated to mainProduct
  @override
  String get order => _json.order ?? mainProduct?.order ?? super.order;
  @override
  Icon get icon => _json.hasIcon ? super.icon : mainProduct?.icon ?? super.icon;
  @override
  ItemSubgroup? get subgroup => super.subgroup ?? mainProduct?.subgroup;

  // Delegated fields
  double get energyRequired => _json.energyRequired ?? 0.5;
  double get emissionsMultiplier => _json.emissionsMultiplier ?? 1;
  double get maximumProductivity => _json.maximumProductivity ?? 3;

  bool get hideFromStats => _json.hideFromStats ?? false;
  bool get allowDecomposition => _json.allowDecomposition ?? true;
  bool get allowAsIntermediate => _json.allowAsIntermediate ?? true;

  bool get allowConsumption => _json.allowConsumption ?? true;
  bool get allowSpeed => _json.allowSpeed ?? true;
  bool get allowProductivity => _json.allowProductivity ?? false;
  bool get allowPollution => _json.allowPollution ?? true;
  bool get allowQuality => _json.allowQuality ?? true;

  bool get canSetQuality => _json.canSetQuality ?? true;

  // Calculated fields
  final Set<String> categories;

  final List<Ingredient> ingredients;
  final List<Product> results;

  final List<SurfaceCondition>? surfaceConditions;

  // Late fields
  Set<CraftingMachine> get allowedCraftingMachines =>
      _allowedCraftingMachines.value;

  Set<Surface> get allowedSurfaces => _allowedSurfaces.value;

  Craftable? get mainProduct => _mainProduct.value;

  Set<String> get allowedModuleCategories => _allowedModuleCategories.value;

  bool get enabled => _enabled.value;

  late final ComplexRelationship<Set<CraftingMachine>>
  _allowedCraftingMachines = ComplexRelationship(
    _database._resolveMachineToRecipes,
  );

  late final ComplexRelationship<Set<Surface>> _allowedSurfaces =
      ComplexRelationship(_database._resolveRecipeToSurface);

  late final SimpleRelationship<Craftable?> _mainProduct = SimpleRelationship(
    () {
      var mpFromJson = _database.craftables[_json.mainProduct];

      if (mpFromJson != null) {
        return mpFromJson;
      } else if (results.length == 1) {
        return results.first.item;
      } else {
        return null;
      }
    },
  );

  late final SimpleRelationship<Set<String>> _allowedModuleCategories =
      SimpleRelationship(
        () => _json.allowedModuleCategories != null
            ? Set.unmodifiable(_json.allowedModuleCategories!)
            : _database.allModuleCategories,
      );

  late final ComplexRelationship<bool> _enabled = ComplexRelationship(
    _database._resolveRecipeEnabled,
  );

  Recipe.fromJsonObject(super.database, RecipeJson super.json)
    : _json = json,
      categories = json.categories != null
          ? Set.unmodifiable(json.categories!)
          : const {'crafting'},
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
  Iterable<Relationship> getRelationships() => super
      .getRelationships()
      .followedBy(
        ingredients.expand((ingredient) => ingredient.getRelationships()),
      )
      .followedBy(results.expand((product) => product.getRelationships()))
      .followedBy([
        _allowedCraftingMachines,
        _allowedSurfaces,
        _mainProduct,
        _allowedModuleCategories,
        _enabled,
      ]);
}

abstract class Ingredient implements HasRelationships {
  IngredientJson get _json;
  Craftable get item;
  ProductType get type;

  // Delegated fields
  String get name => _json.name;
  double get amount => _json.amount;
  double get ignoredByStats => _json.ignoredByStats ?? 0;

  Ingredient();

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
  final Database _database;
  @override
  final ItemIngredientJson _json;
  @override
  ProductType get type => ProductType.item;

  // Delegated fields
  int get qualityChange => _json.qualityChange ?? 0;
  double get spoilWeight => _json.spoilWeight ?? 1;

  // Late fields
  @override
  Item get item => _item.value;

  Quality? get qualityMin => _qualityMin.value;
  Quality? get qualityMax => _qualityMax.value;

  late final SimpleRelationship<Item> _item = SimpleRelationship(
    () => _database.items[_json.name]!,
  );

  late final SimpleRelationship<Quality?> _qualityMin = SimpleRelationship(
    () => _database.qualities[_json.qualityMin],
  );
  late final SimpleRelationship<Quality?> _qualityMax = SimpleRelationship(
    () => _database.qualities[_json.qualityMax],
  );

  ItemIngredient.fromJsonObject(this._database, this._json);

  @override
  Iterable<Relationship> getRelationships() => [
    _item,
    _qualityMin,
    _qualityMax,
  ];
}

class FluidIngredient extends Ingredient {
  final Database _database;
  @override
  final FluidIngredientJson _json;
  @override
  ProductType get type => ProductType.fluid;

  // Delegated fields
  double get minimumTemperature =>
      _json.minimumTemperature ?? _json.temperature ?? item.defaultTemperature;
  double get maximumTemperature =>
      _json.maximumTemperature ?? _json.temperature ?? item.maxTemperature;

  // Late fields
  @override
  Fluid get item => _item.value;

  late final SimpleRelationship<Fluid> _item = SimpleRelationship(
    () => _database.fluids[_json.name]!,
  );

  FluidIngredient.fromJsonObject(this._database, this._json);

  @override
  Iterable<Relationship> getRelationships() => [_item];
}

abstract class Product implements HasRelationships {
  ProductJson get _json;
  Craftable get item;
  ProductType get type;

  double get avgAmount;

  // Delegated fields
  String get name => _json.name;

  double? get amount => _json.amount;
  double? get amountMin => _json.amountMin ?? _json.amount;
  double? get amountMax => _json.amountMax ?? _json.amount;

  double get ignoredByStats => _json.ignoredByStats ?? 0;
  double get ignoredByProductivity =>
      _json.ignoredByProductivity ?? ignoredByStats;

  double get independentProbability => _json.independentProbability ?? 1;
  SharedProbabilityDefinition get sharedProbability =>
      _json.sharedProbability ?? const SharedProbabilityDefinition(0, 1);

  Product();

  factory Product.fromJsonObject(Database database, ProductJson json) =>
      switch (json.type) {
        'item' => ItemProduct.fromJsonObject(database, json as ItemProductJson),
        _ => FluidProduct.fromJsonObject(database, json as FluidProductJson),
      };
}

class ItemProduct extends Product {
  final Database _database;
  @override
  final ItemProductJson _json;
  @override
  ProductType get type => ProductType.item;

  // Delegated fields
  double get extraCountFraction => _json.extraCountFraction ?? 0;

  double get percentSpoiled => _json.percentSpoiled ?? 0;
  bool get alwaysFresh => _json.alwaysFresh ?? false;
  bool get resetFreshnessOnCraft => _json.resetFreshnessOnCraft ?? false;

  int get qualityChange => _json.qualityChange ?? 0;
  bool get affectedByQuality => _json.affectedByQuality ?? true;

  // Calculated fields
  @override
  final double avgAmount;

  // Late fields
  @override
  Item get item => _item.value;

  Quality? get qualityMin => _qualityMin.value;
  Quality? get qualityMax => _qualityMax.value;

  late final SimpleRelationship<Item> _item = SimpleRelationship(
    () => _database.items[_json.name]!,
  );

  late final SimpleRelationship<Quality?> _qualityMin = SimpleRelationship(
    () => _database.qualities[_json.qualityMin],
  );
  late final SimpleRelationship<Quality?> _qualityMax = SimpleRelationship(
    () => _database.qualities[_json.qualityMax],
  );

  ItemProduct.fromJsonObject(this._database, this._json)
    : avgAmount = _calculateAvgAmount(
        amount: _json.amount,
        amountMin: _json.amountMin,
        amountMax: _json.amountMax,
        extraCountFraction: _json.extraCountFraction,
        independentProbability: _json.independentProbability,
        sharedProbability: _json.sharedProbability,
      );

  @override
  Iterable<Relationship> getRelationships() => [
    _item,
    _qualityMin,
    _qualityMax,
  ];
}

class FluidProduct extends Product {
  final Database _database;
  @override
  final FluidProductJson _json;
  @override
  ProductType get type => ProductType.fluid;

  // Delegated fields
  double get temperature => _json.temperature ?? item.defaultTemperature;

  // Calculated fields
  @override
  final double avgAmount;

  // Late fields
  @override
  Fluid get item => _item.value;

  late final SimpleRelationship<Fluid> _item = SimpleRelationship(
    () => _database.fluids[_json.name]!,
  );

  FluidProduct.fromJsonObject(this._database, this._json)
    : avgAmount = _calculateAvgAmount(
        amount: _json.amount,
        amountMin: _json.amountMin,
        amountMax: _json.amountMax,
        independentProbability: _json.independentProbability,
        sharedProbability: _json.sharedProbability,
      );

  @override
  Iterable<Relationship> getRelationships() => [_item];
}

class SurfaceCondition {
  final SurfaceConditionJson _json;

  // Delegated fields
  String get property => _json.property;
  double get min => _json.min ?? double.negativeInfinity;
  double get max => _json.max ?? double.infinity;

  SurfaceCondition.fromJsonObject(this._json);
}

enum ProductType { item, fluid }

double _calculateAvgAmount({
  required double? amount,
  required double? amountMin,
  required double? amountMax,
  double? extraCountFraction,
  required double? independentProbability,
  required SharedProbabilityDefinition? sharedProbability,
}) {
  // TODO - Figure out how amountMin and amountMax affect the output
  amount ??= 0;
  independentProbability ??= 1;
  sharedProbability ??= const SharedProbabilityDefinition(0, 1);
  extraCountFraction ??= 0;

  return amount *
          independentProbability *
          (sharedProbability.max - sharedProbability.min) +
      extraCountFraction;
}
