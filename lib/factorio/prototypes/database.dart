part of 'prototypes.dart';

typedef UtilityConstants = UtilityConstantsJson;

extension AddToSubset<K, V> on Map<K, Set<V>> {
  void addToOrCreateSubset(K key, V item) =>
      update(key, (itemSet) => itemSet..add(item), ifAbsent: () => {item});

  void makeSubsetsImmutable() =>
      updateAll((_, itemSet) => Set.unmodifiable(itemSet));
}

class Database {
  final DataDump dataDump;

  late final Map<String, Beacon> beacons;
  late final Map<String, CraftingMachine> craftingMachines;
  late final Map<String, Fluid> fluids;
  late final Map<String, ItemGroup> groups;
  late final Map<String, Item> items;
  late final Map<String, MiningDrill> miningDrills;
  late final Map<String, OffshorePump> offshorePumps;
  late final Map<String, Pump> pumps;
  late final Map<String, Quality> qualities;
  late final Map<String, Recipe> recipes;
  late final Map<String, ResourceEntity> resources;
  late final Map<String, ItemSubgroup> subgroups;
  late final Map<String, Surface> surfaces;
  late final Map<String, Technology> technologies;
  late final Map<String, CargoWagon> cargoWagons;
  late final Map<String, FluidWagon> fluidWagons;

  late final Map<String, Module> modules;
  late final Map<String, Entity> entities;
  late final Map<String, Craftable> craftables;

  late final Quality defaultQuality;
  late final Set<String> allModuleCategories;

  late final List<Prototype> allPrototypes;

  UtilityConstants get utilityConstants => dataDump.utilityConstants;

  Database(this.dataDump) {
    beacons = _convertJsonObjectToPrototype(
      dataDump.beacons,
      Beacon.fromJsonObject,
    );
    craftingMachines = _convertJsonObjectToPrototype(
      dataDump.craftingMachines,
      CraftingMachine.fromJsonObject,
    );
    fluids = _convertJsonObjectToPrototype(
      dataDump.fluids,
      Fluid.fromJsonObject,
    );
    groups = _convertJsonObjectToPrototype(
      dataDump.groups,
      ItemGroup.fromJsonObject,
    );
    items = _convertJsonObjectToPrototype(dataDump.items, Item.fromJsonObject);
    miningDrills = _convertJsonObjectToPrototype(
      dataDump.miningDrills,
      MiningDrill.fromJsonObject,
    );
    offshorePumps = _convertJsonObjectToPrototype(
      dataDump.offshorePumps,
      OffshorePump.fromJsonObject,
    );
    pumps = _convertJsonObjectToPrototype(dataDump.pumps, Pump.fromJsonObject);
    qualities = _convertJsonObjectToPrototype(
      dataDump.qualities,
      Quality.fromJsonObject,
    );
    recipes = _convertJsonObjectToPrototype(
      dataDump.recipes,
      Recipe.fromJsonObject,
    );
    resources = _convertJsonObjectToPrototype(
      dataDump.resources,
      ResourceEntity.fromJsonObject,
    );
    subgroups = _convertJsonObjectToPrototype(
      dataDump.subgroups,
      ItemSubgroup.fromJsonObject,
    );
    surfaces = _convertJsonObjectToPrototype(
      Map<String, PrototypeWithIconJson>.of(dataDump.surfaces)
        ..addAll(dataDump.planets),
      Surface.fromJsonObject,
    );
    technologies = _convertJsonObjectToPrototype(
      dataDump.technologies,
      Technology.fromJsonObject,
    );
    cargoWagons = _convertJsonObjectToPrototype(
      dataDump.cargoWagons,
      CargoWagon.fromJsonObject,
    );
    fluidWagons = _convertJsonObjectToPrototype(
      dataDump.fluidWagons,
      FluidWagon.fromJsonObject,
    );

    modules = Map.unmodifiableOf(
      Map.fromEntries(items.entries.whereType<MapEntry<String, Module>>()),
    );
    entities = Map.unmodifiableOf(
      Map.of(craftingMachines)
        ..addAll(miningDrills)
        ..addAll(offshorePumps)
        ..addAll(pumps)
        ..addAll(resources)
        ..addAll(cargoWagons)
        ..addAll(fluidWagons),
    );
    craftables = Map.unmodifiableOf(Map.of(items)..addAll(fluids));

    defaultQuality = qualities['normal']!;
    allModuleCategories = Set.unmodifiable(
      modules.values.map((module) => module.category),
    );

    allPrototypes = List.unmodifiableOf([
      ...beacons.values,
      ...craftingMachines.values,
      ...fluids.values,
      ...groups.values,
      ...items.values,
      ...miningDrills.values,
      ...offshorePumps.values,
      ...pumps.values,
      ...qualities.values,
      ...recipes.values,
      ...resources.values,
      ...subgroups.values,
      ...surfaces.values,
      ...technologies.values,
      ...cargoWagons.values,
      ...fluidWagons.values,
    ]);

    for (var relationShip in allPrototypes.expand(
      (prototype) => prototype.getRelationships(),
    )) {
      relationShip.resolve();
    }
  }

  Map<String, P> _convertJsonObjectToPrototype<
    P extends Prototype,
    J extends PrototypeJson
  >(Map<String, J> jsonMap, P Function(Database, J) mappingFunction) =>
      Map.unmodifiableOf(
        jsonMap.map(
          (key, jsonObject) => MapEntry(key, mappingFunction(this, jsonObject)),
        ),
      );

  void _resolveFuelCategoryRelationships() {
    Map<String, Set<Item>> fuelCategoryToItems = {};
    Map<String, Set<PoweredEntity>> fuelCategoryToMachines = {};

    var fuelItems = items.values
        .where((item) => item.fuelValue > 0)
        .toList(growable: false);
    var burnerEntities = entities.values
        .whereType<PoweredEntity>()
        .where(
          (poweredEntity) => poweredEntity.energySource is BurnerEnergySource,
        )
        .toList(growable: false);

    for (var fuelItem in fuelItems) {
      for (var cat in fuelItem.fuelCategories) {
        fuelCategoryToItems.addToOrCreateSubset(cat, fuelItem);
      }
    }

    for (var burnerEntity in burnerEntities) {
      for (var cat
          in (burnerEntity.energySource as BurnerEnergySource).fuelCategories) {
        fuelCategoryToMachines.addToOrCreateSubset(cat, burnerEntity);
      }
    }

    for (var item in items.values) {
      if (item.fuelValue == 0) {
        item._consumedAsFuelBy.value = const {};
      } else {
        item._consumedAsFuelBy.value = Set.unmodifiable(
          item.fuelCategories.expand(
            (cat) => fuelCategoryToMachines[cat] ?? const {},
          ),
        );
      }
    }

    for (var burnerEntity in burnerEntities) {
      var burnerSource = burnerEntity.energySource as BurnerEnergySource;
      burnerSource._acceptedFuels.value = Set.unmodifiable(
        burnerSource.fuelCategories.expand(
          (cat) => fuelCategoryToItems[cat] ?? const {},
        ),
      );
    }
  }

  void _resolvedCraftableRecipeRelationships() {
    Map<Craftable, Set<Recipe>> itemsToConsumedBy = {};
    Map<Craftable, Set<Recipe>> itemsToProducedBy = {};

    for (var recipe in recipes.values) {
      for (var ingredient in recipe.ingredients) {
        itemsToConsumedBy.addToOrCreateSubset(ingredient.item, recipe);
      }

      for (var product in recipe.results) {
        itemsToProducedBy.addToOrCreateSubset(product.item, recipe);
      }
    }

    itemsToConsumedBy.makeSubsetsImmutable();
    itemsToProducedBy.makeSubsetsImmutable();

    for (var craftable in craftables.values) {
      craftable._consumedBy.value = itemsToConsumedBy[craftable] ?? const {};
      craftable._producedBy.value = itemsToProducedBy[craftable] ?? const {};
    }
  }

  void _resolveSpentFluids() {
    Map<Fluid, Set<Fluid>> producedBySpending = {};
    Map<Fluid, Set<PoweredEntity>> producedInEntityBySpending = {};

    for (var fluid in fluids.values.where(
      (fluid) => fluid.spentFluid != null,
    )) {
      producedBySpending.addToOrCreateSubset(fluid.spentFluid!.fluid, fluid);
    }

    for (var poweredEntity in entities.values.whereType<PoweredEntity>()) {
      var energySource = poweredEntity.energySource;

      if (energySource is FluidEnergySource &&
          energySource.spentFluid != null) {
        producedInEntityBySpending.addToOrCreateSubset(
          energySource.spentFluid!.fluid,
          poweredEntity,
        );
      }
    }

    producedBySpending.makeSubsetsImmutable();
    producedInEntityBySpending.makeSubsetsImmutable();

    for (var fluid in fluids.values) {
      fluid._producedBySpending.value = producedBySpending[fluid] ?? const {};
      fluid._producedInEntityBySpending.value =
          producedInEntityBySpending[fluid] ?? const {};
    }
  }

  void _resolveBurningAndSpoiling() {
    Map<Item, Set<Item>> itemToProducedByBurning = {};
    Map<Item, Set<Item>> itemToProducedBySpoiling = {};

    for (var item in items.values) {
      if (item.burntResult != null) {
        itemToProducedByBurning.addToOrCreateSubset(item.burntResult!, item);
      }

      if (item.spoilResult != null) {
        itemToProducedBySpoiling.addToOrCreateSubset(item.spoilResult!, item);
      }
    }

    itemToProducedByBurning.makeSubsetsImmutable();
    itemToProducedBySpoiling.makeSubsetsImmutable();

    for (var item in items.values) {
      item._producedByBurning.value = itemToProducedByBurning[item] ?? const {};
      item._producedBySpoiling.value =
          itemToProducedBySpoiling[item] ?? const {};
    }
  }

  void _resolveItemWeights() {
    Map<Recipe, double> recipeWeights = {};
    Set<Recipe> circularRecipes = {};

    for (var item in items.values) {
      _traverseRecipeTreeAndReturnIsCircular(
        recipeWeights,
        {},
        circularRecipes,
        item,
      );
    }
  }

  void _resolveMachineToRecipes() {
    Map<String, Set<Recipe>> craftingCatToRecipes = {};
    Map<String, Set<CraftingMachine>> craftingCatToMachines = {};

    for (var recipe in recipes.values) {
      for (var category in recipe.categories) {
        craftingCatToRecipes.addToOrCreateSubset(category, recipe);
      }
    }

    for (var machine in craftingMachines.values) {
      for (var category in machine.craftingCategories) {
        craftingCatToMachines.addToOrCreateSubset(category, machine);
      }
    }

    for (var recipe in recipes.values) {
      recipe._allowedCraftingMachines.value = Set.unmodifiable(
        recipe.categories.expand(
          (cat) => craftingCatToMachines[cat] ?? const [],
        ),
      );
    }

    for (var machine in craftingMachines.values) {
      machine._allowedRecipes.value = Set.unmodifiable(
        machine.craftingCategories.expand(
          (cat) => craftingCatToRecipes[cat] ?? const [],
        ),
      );
    }
  }

  void _resolveRecipeEnabled() {
    var recipesEnabledByTech = technologies.values
        .where((tech) => tech.enabled)
        .expand((tech) => tech.effects)
        .whereType<UnlockRecipeModifier>()
        .map((modifier) => modifier.recipe)
        .toSet();

    for (var recipe in recipes.values) {
      recipe._enabled.value =
          recipe._json.enabled != false ||
          recipesEnabledByTech.contains(recipe);
    }
  }

  void _resolveRecipeToSurface() {
    Map<Surface, Set<Recipe>> surfaceToRecipeMap = {};

    var setOfAllSurfaces = Set.unmodifiable(surfaces.values);

    for (var recipe in recipes.values) {
      var surfaceConditions = recipe.surfaceConditions;

      late Set<Surface> validSurfaces;
      if (surfaceConditions == null) {
        validSurfaces = setOfAllSurfaces;
      } else {
        validSurfaces = Set.unmodifiable(
          surfaces.values.where(
            (surface) => surfaceConditions.every((condition) {
              var property = surface.surfaceProperties[condition.property];

              return property != null &&
                  property <= condition.max &&
                  property >= condition.min;
            }),
          ),
        );
      }

      recipe._allowedSurfaces.value = validSurfaces;

      for (var surface in validSurfaces) {
        surfaceToRecipeMap.addToOrCreateSubset(surface, recipe);
      }
    }

    surfaceToRecipeMap.makeSubsetsImmutable();

    for (var surface in surfaces.values) {
      surface._allowedRecipes.value = surfaceToRecipeMap[surface] ?? const {};
    }
  }

  // TODO - Assumes chains have no forks or loops. Must confirm
  void _resolveQualityChains() {
    for (var quality in qualities.values) {
      var next = quality.next;

      if (next != null) {
        next._previous.value = quality;
      }
    }

    for (var quality in qualities.values.where(
      (quality) => !quality._previous.resolved,
    )) {
      quality._previous.value = null;
    }

    List<List<Quality>> qualityChains = [];
    Set<Quality> visitedQualities = {};

    for (var quality in qualities.values) {
      List<Quality>? nextChain;
      List<Quality>? previousChain;

      if (visitedQualities.contains(quality.next)) {
        nextChain = qualityChains.firstWhere(
          (chain) => chain.first == quality.next,
        );
      }
      if (visitedQualities.contains(quality.previous)) {
        previousChain = qualityChains.firstWhere(
          (chain) => chain.last == quality.previous,
        );
      }

      if (nextChain != null && previousChain != null) {
        previousChain
          ..add(quality)
          ..addAll(nextChain);
        qualityChains.remove(nextChain);
      } else if (nextChain == null && previousChain == null) {
        qualityChains.add([quality]);
      } else {
        previousChain?.add(quality);
        nextChain?.insert(0, quality);
      }

      visitedQualities.add(quality);
    }

    for (var chain in qualityChains) {
      chain = List.unmodifiableOf(chain);

      for (var quality in chain) {
        quality._qualityChain.value = chain;
      }
    }
  }

  bool _traverseRecipeTreeAndReturnIsCircular(
    Map<Recipe, double> recipeWeights,
    Set<Recipe> traversedRecipes,
    Set<Recipe> circularRecipes,
    Item item,
  ) {
    if (item._weight._resolved) {
      return false;
    }

    if (item._json.weight != null) {
      item._weight.value = item._json.weight!;
      return false;
    }

    if (item.flags.contains('spawnable') ||
        item.flags.contains('only-in-cursor')) {
      item._weight.value = 0;
      return false;
    }

    late Recipe recipe;
    var recipesToConsider = item.producedBy
        .where(
          (recipe) =>
              !recipe.hidden && recipe.enabled && recipe.allowDecomposition,
        )
        .toList(growable: false);

    if (recipesToConsider.isEmpty) {
      item._weight.value = utilityConstants.defaultItemWeight;
      return false;
    } else if (recipesToConsider.length == 1) {
      recipe = recipesToConsider.first;
    } else {
      recipe = recipesToConsider.reduce(
        (recipe1, recipe2) =>
            _sortByName(recipe1, recipe2, item) ??
            _sortByCatalyst(recipe1, recipe2, item) ??
            _sortByIsIntermediate(recipe1, recipe2) ??
            _sortBySubgroup(recipe1, recipe2) ??
            (recipe1.compareTo(recipe2) <= 0 ? recipe1 : recipe2),
      );
    }

    if (traversedRecipes.contains(recipe) || circularRecipes.contains(recipe)) {
      item._weight.value = utilityConstants.defaultItemWeight;
      circularRecipes.addAll(traversedRecipes);
      return true;
    }

    var recipeWeight = recipeWeights[recipe];
    if (recipeWeight == null) {
      traversedRecipes.add(recipe);

      // Resolve all required ingredients
      var unresolvedIngredients = recipe.ingredients
          .whereType<ItemIngredient>()
          .map((ingredient) => ingredient.item)
          .where((item) => !item._weight._resolved);
      for (var ingredientItem in unresolvedIngredients) {
        if (_traverseRecipeTreeAndReturnIsCircular(
          recipeWeights,
          traversedRecipes,
          circularRecipes,
          ingredientItem,
        )) {
          item._weight.value = utilityConstants.defaultItemWeight;
          return true;
        }
      }

      traversedRecipes.remove(recipe);

      recipeWeight = recipe.ingredients.fold<double>(
        0,
        (sum, ingredient) =>
            sum +
            switch (ingredient.type) {
              ProductType.item =>
                (ingredient as ItemIngredient).item.weight * ingredient.amount,
              ProductType.fluid => ingredient.amount * 100,
            },
      );
      recipeWeights[recipe] = recipeWeight;
    }

    if (recipeWeight == 0) {
      item._weight.value = utilityConstants.defaultItemWeight;
      return false;
    }

    var productCount = recipe.results.fold(
      0.0,
      (sum, product) => sum + product.avgAmount,
    );

    if (productCount == 0) {
      item._weight.value = utilityConstants.defaultItemWeight;
      return false;
    }

    var intermediateResult =
        (recipeWeight / productCount) * item.ingredientToWeightCoeffecient;

    if (!recipe.allowProductivity) {
      var simpleResult =
          utilityConstants.defaultRocketLiftWeight / item.stackSize;

      item._weight.value = simpleResult >= intermediateResult
          ? simpleResult
          : intermediateResult;
      return false;
    }

    var stackAmount =
        utilityConstants.defaultRocketLiftWeight /
        intermediateResult /
        item.stackSize;

    if (stackAmount <= 1) {
      item._weight.value = intermediateResult;
    } else {
      item._weight.value =
          utilityConstants.defaultRocketLiftWeight /
          stackAmount.floorToDouble() /
          item.stackSize;
    }
    return false;
  }

  Recipe? _sortByName(Recipe recipe1, Recipe recipe2, Item item) {
    if (recipe1.name == item.name) {
      return recipe1;
    } else if (recipe2.name == item.name) {
      return recipe2;
    } else {
      return null;
    }
  }

  Recipe? _sortByCatalyst(Recipe recipe1, Recipe recipe2, Item item) {
    var recipe1IsCatalyst = _isCatalyst(recipe1, item);
    var recipe2IsCatalyst = _isCatalyst(recipe2, item);

    if (!recipe1IsCatalyst && recipe2IsCatalyst) {
      return recipe1;
    } else if (recipe1IsCatalyst && !recipe2IsCatalyst) {
      return recipe2;
    } else {
      return null;
    }
  }

  Recipe? _sortByIsIntermediate(Recipe recipe1, Recipe recipe2) {
    if (recipe1.allowAsIntermediate && !recipe2.allowAsIntermediate) {
      return recipe1;
    } else if (!recipe1.allowAsIntermediate && recipe2.allowAsIntermediate) {
      return recipe2;
    } else {
      return null;
    }
  }

  Recipe? _sortBySubgroup(Recipe recipe1, Recipe recipe2) {
    if (recipe1.subgroup == null || recipe2.subgroup == null) {
      return null;
    }

    var subgroupOrdering = recipe1.subgroup!.compareTo(recipe2.subgroup!);

    if (subgroupOrdering < 0) {
      return recipe1;
    } else if (subgroupOrdering > 0) {
      return recipe2;
    } else {
      return null;
    }
  }

  bool _isCatalyst(Recipe recipe, Item item) =>
      recipe.ingredients.any((ingredient) => ingredient.item == item) &&
      recipe.results.any((product) => product.item == item);
}

abstract class Relationship<T> {
  late final T _value;
  bool _resolved = false;

  bool get resolved => _resolved;

  T get value {
    resolve();

    return _value;
  }

  void resolve();
}

class ComplexRelationship<T> extends Relationship<T> {
  final Function() _setValue;

  ComplexRelationship(this._setValue);

  set value(T toSet) {
    if (!_resolved) {
      _value = toSet;
      _resolved = true;
    }
  }

  @override
  void resolve() {
    if (!_resolved) {
      _setValue();
    }
  }
}

class SimpleRelationship<T> extends Relationship<T> {
  final T Function() _resolveValue;

  SimpleRelationship(this._resolveValue);

  @override
  void resolve() {
    if (!_resolved) {
      _value = _resolveValue();
      _resolved = true;
    }
  }
}

abstract class HasRelationships {
  Iterable<Relationship> getRelationships();
}
