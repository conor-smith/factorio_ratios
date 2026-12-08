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
  Set<CraftingMachine> get allowedCraftingMachines => _allowedCraftingMachines;
  Set<Surface> get allowedSurfaces => _allowedSurfaces;

  Craftable? get mainProduct => _mainProduct;

  Set<String> get allowedModuleCategories => _allowedModuleCategories;

  bool get enabled => _enabled;

  late final Set<CraftingMachine> _allowedCraftingMachines;
  late final Set<Surface> _allowedSurfaces;

  late final Craftable? _mainProduct;

  late final Set<String> _allowedModuleCategories;

  late final bool _enabled;

  Recipe.fromJsonObject(RecipeJson super.json)
    : _json = json,
      categories = json.categories != null
          ? Set.unmodifiable(json.categories!)
          : const {'crafting'},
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

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    for (var ingredient in ingredients) {
      ingredient._buildRelationships(database);
    }
    for (var product in results) {
      product._buildRelationships(database);
    }

    _allowedCraftingMachines = Set.unmodifiable(
      categories.expand(
        (category) =>
            complexRelationships.craftingCategoriesToMachines[category] ??
            const {},
      ),
    );
    // TODO - optimise?
    _allowedSurfaces = surfaceConditions == null
        ? Set.unmodifiable(database.surfaces.values)
        : Set.unmodifiable(
            database.surfaces.values.where(
              (surface) => surfaceConditions!.every((condition) {
                var surfaceProperty =
                    surface.surfaceProperties[condition.property];

                return surfaceProperty != null &&
                    surfaceProperty >= condition.min &&
                    surfaceProperty <= condition.max;
              }),
            ),
          );

    if (_json.mainProduct?.isNotEmpty ?? false) {
      _mainProduct = database.craftables[_json.mainProduct]!;
    } else if (results.length == 1) {
      _mainProduct = results[0].item;
    } else {
      _mainProduct = null;
    }

    _allowedModuleCategories = _json.allowedModuleCategories != null
        ? Set.unmodifiable(_json.allowedModuleCategories!)
        : complexRelationships.allModuleCategories;

    // True if _json.enabled is null or true
    if (_json.enabled != false) {
      _enabled = true;
    } else {
      // TODO - Optimise this maybe
      _enabled = database.technologies.values.any(
        (technology) =>
            technology.enabled &&
            technology.effects.whereType<UnlockRecipeModifier>().any(
              (unlockRecipeModifier) =>
                  unlockRecipeModifier._json.recipe == name,
            ),
      );
    }
  }
}

abstract class Ingredient {
  IngredientJson get _json;
  Craftable get item;
  ProductType get type;

  // Delegated fields
  String get name => _json.name;
  double get amount => _json.amount;
  double get ignoredByStats => _json.ignoredByStats ?? 0;

  Ingredient();

  factory Ingredient.fromJsonObject(IngredientJson json) => switch (json.type) {
    'item' => ItemIngredient.fromJsonObject(json as ItemIngredientJson),
    _ => FluidIngredient.fromJsonObject(json as FluidIngredientJson),
  };

  void _buildRelationships(Database database);
}

class ItemIngredient extends Ingredient {
  @override
  final ItemIngredientJson _json;
  @override
  ProductType get type => ProductType.item;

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

  @override
  void _buildRelationships(Database database) {
    _item = database.items[_json.name]!;

    _qualityMin = database.qualities[_json.qualityMin];
    _qualityMax = database.qualities[_json.qualityMax];
  }
}

class FluidIngredient extends Ingredient {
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
  Fluid get item => _item;

  late final Fluid _item;

  FluidIngredient.fromJsonObject(this._json);

  @override
  void _buildRelationships(Database database) =>
      _item = database.fluids[_json.name]!;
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

  factory Product.fromJsonObject(ProductJson json) => switch (json.type) {
    'item' => ItemProduct.fromJsonObject(json as ItemProductJson),
    _ => FluidProduct.fromJsonObject(json as FluidProductJson),
  };

  void _buildRelationships(Database database);
}

class ItemProduct extends Product {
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

  // Late fields
  @override
  Item get item => _item;

  Quality? get qualityMin => _qualityMin;
  Quality? get qualityMax => _qualityMax;

  late final Item _item;

  late final Quality? _qualityMin;
  late final Quality? _qualityMax;

  @override
  void _buildRelationships(Database database) {
    _item = database.items[_json.name]!;

    _qualityMin = database.qualities[_json.qualityMin];
    _qualityMax = database.qualities[_json.qualityMax];
  }
}

class FluidProduct extends Product {
  @override
  final FluidProductJson _json;
  @override
  ProductType get type => ProductType.fluid;

  // Delegated fields
  double get temperature => _json.temperature ?? item.defaultTemperature;

  // Late fields
  @override
  Fluid get item => _item;

  late final Fluid _item;

  FluidProduct.fromJsonObject(this._json);

  @override
  void _buildRelationships(Database database) =>
      _item = database.fluids[_json.name]!;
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
