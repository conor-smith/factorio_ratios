part of 'prototypes.dart';

class Database {
  final Map<String, Beacon> beacons;
  final Map<String, CraftingMachine> craftingMachines;
  final Map<String, Fluid> fluids;
  final Map<String, ItemGroup> groups;
  final Map<String, Item> items;
  final Map<String, MiningDrill> miningDrills;
  final Map<String, Module> modules;
  final Map<String, OffshorePump> offshorePumps;
  final Map<String, Pump> pumps;
  final Map<String, Quality> qualities;
  final Map<String, Recipe> recipes;
  final Map<String, ResourceEntity> resources;
  final Map<String, ItemSubgroup> subgroups;
  final Map<String, Surface> surfaces;
  final Map<String, Technology> technologies;
  final Map<String, CargoWagon> cargoWagons;
  final Map<String, FluidWagon> fluidWagons;

  final Map<String, Entity> entities;
  final Map<String, Craftable> craftables;

  final Quality defaultQuality;

  Database(DataDump dataDump)
    : this._(
        beacons: _convertToPrototypeMap(
          dataDump.beacons,
          Beacon.fromJsonObject,
        ),
        craftingMachines: _convertToPrototypeMap(
          dataDump.craftingMachines,
          CraftingMachine.fromJsonObject,
        ),
        fluids: _convertToPrototypeMap(dataDump.fluids, Fluid.fromJsonObject),
        groups: _convertToPrototypeMap(
          dataDump.groups,
          ItemGroup.fromJsonObject,
        ),
        items: _convertToPrototypeMap(dataDump.items, Item.fromJsonObject),
        miningDrills: _convertToPrototypeMap(
          dataDump.miningDrills,
          MiningDrill.fromJsonObject,
        ),
        offshorePumps: _convertToPrototypeMap(
          dataDump.offshorePumps,
          OffshorePump.fromJsonObject,
        ),
        pumps: _convertToPrototypeMap(dataDump.pumps, Pump.fromJsonObject),
        qualities: _convertToPrototypeMap(
          dataDump.qualities,
          Quality.fromJsonObject,
        ),
        recipes: _convertToPrototypeMap(
          dataDump.recipes,
          Recipe.fromJsonObject,
        ),
        resources: _convertToPrototypeMap(
          dataDump.resources,
          ResourceEntity.fromJsonObject,
        ),
        subgroups: _convertToPrototypeMap(
          dataDump.subgroups,
          ItemSubgroup.fromJsonObject,
        ),
        surfaces: _convertToPrototypeMap(
          dataDump.surfaces,
          Surface.fromJsonObject,
        ),
        technologies: _convertToPrototypeMap(
          dataDump.technologies,
          Technology.fromJsonObject,
        ),
        cargoWagons: _convertToPrototypeMap(
          dataDump.cargoWagons,
          CargoWagon.fromJsonObject,
        ),
        fluidWagons: _convertToPrototypeMap(
          dataDump.fluidWagons,
          FluidWagon.fromJsonObject,
        ),
      );

  Database._({
    required this.beacons,
    required this.craftingMachines,
    required this.fluids,
    required this.groups,
    required this.items,
    required this.miningDrills,
    required this.offshorePumps,
    required this.pumps,
    required this.qualities,
    required this.recipes,
    required this.resources,
    required this.subgroups,
    required this.surfaces,
    required this.technologies,
    required this.cargoWagons,
    required this.fluidWagons,
  }) : modules = Map.unmodifiableOf(
         (Map.of(items)..removeWhere((_, item) => item is! Module)).cast(),
       ),
       entities = Map.unmodifiableOf(
         Map.of(beacons)
           ..addAll(craftingMachines)
           ..addAll(miningDrills)
           ..addAll(offshorePumps)
           ..addAll(pumps)
           ..addAll(resources)
           ..addAll(cargoWagons)
           ..addAll(fluidWagons),
       ),
       craftables = Map.unmodifiableOf(Map.of(items)..addAll(fluids)),
       defaultQuality = qualities['normal']! {
    Map<String, Set<Recipe>> craftingCategoriesToRecipes = {};
    Map<String, Set<CraftingMachine>> craftingCategoriesToMachines = {};

    Map<String, Set<Item>> fuelCategoriesToItems = {};
    Map<String, Set<Entity>> fuelCategoriesToEntities = {};

    Map<Craftable, Set<Recipe>> itemsToConsumedBy = {};
    Map<Craftable, Set<Recipe>> itemsToProducedBy = {};

    Map<String, Set<MiningDrill>> resourceCategoriesToDrills = {};
    Map<String, Set<ResourceEntity>> resourceCategoriesToResources = {};

    Map<Item, Set<Item>> producedBySpoiling = {};
    Map<Item, Set<Item>> producedByBurning = {};

    for (var recipe in recipes.values) {
      for (var craftingCat in recipe.categories) {
        craftingCategoriesToRecipes.update(
          craftingCat,
          (catRecipes) => catRecipes..add(recipe),
          ifAbsent: () => {recipe},
        );
      }

      for (var ingredient in recipe.ingredients) {
        itemsToConsumedBy.update(
          craftables[ingredient._json.name]!,
          (consumers) => consumers..add(recipe),
          ifAbsent: () => {recipe},
        );
      }
      for (var product in recipe.results) {
        itemsToProducedBy.update(
          craftables[product._json.name]!,
          (producers) => producers..add(recipe),
          ifAbsent: () => {recipe},
        );
      }
    }
    for (var craftingMachine in craftingMachines.values) {
      for (var craftingCat in craftingMachine.craftingCategories) {
        craftingCategoriesToMachines.update(
          craftingCat,
          (catMachines) => catMachines..add(craftingMachine),
          ifAbsent: () => {craftingMachine},
        );
      }
    }

    for (var item in items.values) {
      if (item.fuelValue > 0) {
        for (var fuelCat in item.fuelCategories) {
          fuelCategoriesToItems.update(
            fuelCat,
            (catItems) => catItems..add(item),
            ifAbsent: () => {item},
          );
        }
      }

      var spoilResult = items[item._json.spoilResult];
      if (spoilResult != null) {
        producedBySpoiling.update(
          spoilResult,
          (spoilables) => spoilables..add(item),
          ifAbsent: () => {item},
        );
      }

      var burntResult = items[item._json.burntResult];
      if (burntResult != null) {
        producedByBurning.update(
          burntResult,
          (burnables) => burnables..add(item),
          ifAbsent: () => {item},
        );
      }
    }

    for (var poweredEntity in entities.values.whereType<PoweredEntity>().where(
      (entity) => entity.energySource.type == EnergySourceType.burner,
    )) {
      for (var fuelCat
          in (poweredEntity.energySource as BurnerEnergySource)
              .fuelCategories) {
        fuelCategoriesToEntities.update(
          fuelCat,
          (fuelledEntities) => fuelledEntities..add(poweredEntity),
          ifAbsent: () => {poweredEntity},
        );
      }
    }

    for (var drill in miningDrills.values) {
      for (var resourceCat in drill.resourceCategories) {
        resourceCategoriesToDrills.update(
          resourceCat,
          (catDrills) => catDrills..add(drill),
          ifAbsent: () => {drill},
        );
      }
    }
    for (var resource in resources.values) {
      resourceCategoriesToResources.update(
        resource.category,
        (catResources) => catResources..add(resource),
        ifAbsent: () => {resource},
      );
    }

    var complexRelationships = _ComplexRelationships(
      allModuleCategories: modules.values.map((module) => module.category),
      craftingCategoriesToMachines: craftingCategoriesToMachines,
      craftingCategoriesToRecipes: craftingCategoriesToRecipes,
      fuelCategoriesToItems: fuelCategoriesToItems,
      fuelCategoriesToEntities: fuelCategoriesToEntities,
      itemsToConsumedBy: itemsToConsumedBy,
      itemsToProducedBy: itemsToProducedBy,
      resourceCategoriesToDrills: resourceCategoriesToDrills,
      resourceCategoriesToResources: resourceCategoriesToResources,
      producedBySpoiling: producedBySpoiling,
      producedByBurning: producedByBurning,
    );

    for (Prototype prototype in [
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
    ]) {
      try {
        prototype._buildRelationships(this, complexRelationships);
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered error when building relationships for item ${prototype.name}',
          e,
          st,
        );
      }
    }
  }
}

class _ComplexRelationships {
  final Set<String> allModuleCategories;

  final Map<String, Set<CraftingMachine>> craftingCategoriesToMachines;
  final Map<String, Set<Recipe>> craftingCategoriesToRecipes;

  final Map<String, Set<Item>> fuelCategoriesToItems;
  final Map<String, Set<Entity>> fuelCategoriesToEntities;

  final Map<Craftable, Set<Recipe>> itemsToConsumedBy;
  final Map<Craftable, Set<Recipe>> itemsToProducedBy;

  final Map<String, Set<MiningDrill>> resourceCategoriesToDrills;
  final Map<String, Set<ResourceEntity>> resourceCategoriesToResources;

  final Map<Item, Set<Item>> producedBySpoiling;
  final Map<Item, Set<Item>> producedByBurning;

  _ComplexRelationships({
    required Iterable<String> allModuleCategories,
    required this.craftingCategoriesToMachines,
    required this.craftingCategoriesToRecipes,
    required this.fuelCategoriesToItems,
    required this.fuelCategoriesToEntities,
    required this.itemsToConsumedBy,
    required this.itemsToProducedBy,
    required this.resourceCategoriesToDrills,
    required this.resourceCategoriesToResources,
    required this.producedBySpoiling,
    required this.producedByBurning,
  }) : allModuleCategories = Set.unmodifiable(allModuleCategories) {
    makeInternalSetsUnmodifiable(craftingCategoriesToMachines);
    makeInternalSetsUnmodifiable(craftingCategoriesToRecipes);

    makeInternalSetsUnmodifiable(fuelCategoriesToItems);
    makeInternalSetsUnmodifiable(fuelCategoriesToEntities);

    makeInternalSetsUnmodifiable(itemsToConsumedBy);
    makeInternalSetsUnmodifiable(itemsToProducedBy);

    makeInternalSetsUnmodifiable(resourceCategoriesToDrills);
    makeInternalSetsUnmodifiable(resourceCategoriesToResources);

    makeInternalSetsUnmodifiable(producedBySpoiling);
    makeInternalSetsUnmodifiable(producedByBurning);
  }

  void makeInternalSetsUnmodifiable<K, T>(Map<K, Set<T>> toUpdate) =>
      toUpdate.updateAll((_, elements) => Set.unmodifiable(elements));
}

Map<String, P>
_convertToPrototypeMap<P extends Prototype, J extends PrototypeJson>(
  Map<String, J> jsonObjects,
  P Function(J) mappingFunction,
) => Map.unmodifiableOf(
  jsonObjects.map((key, jsonObject) {
    try {
      return MapEntry(key, mappingFunction(jsonObject));
    } catch (e, st) {
      throw FactorioException.withCause(
        'Encountered exception when building prototype ${jsonObject.name} of type ${jsonObject.type}',
        e,
        st,
      );
    }
  }),
);
