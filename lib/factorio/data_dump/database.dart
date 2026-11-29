part of 'data_dump.dart';

class Database {
  late final Map<String, SolidItem> solidItems;
  late final Map<String, Fluid> fluids;
  late final Map<String, Recipe> recipes;
  late final Map<String, CraftingMachine> craftingMachines;
  late final Map<String, ItemGroup> groups;
  late final Map<String, ItemSubgroup> subgroups;
  late final Map<String, Quality> qualities;
  late final Map<String, Surface> surfaces;
  late final Map<String, Technology> technologies;

  // TODO
  late final Set<String> allModuleCategories = throw UnimplementedError();

  late final Map<String, List<CraftingMachine>> craftingCategoriesToMachines;
  late final Map<String, List<Recipe>> craftingCategoriesToRecipes;

  late final Map<String, List<CraftingMachine>> fuelCategoriesToMachines;
  late final Map<String, List<SolidItem>> fuelCategoriesToItems;

  Database.fromJson(Map dataDumpJson) {
    solidItems = _deserialisePrototypes(dataDumpJson, const [
      'item',
      'module',
      'gun',
      'ammo',
      'armor',
      'repair-tool',
      'tool',
      'item-with-entity-data',
      'capsule',
      'rail-planner',
      'space-platform-starter-pack',
      'blueprint',
      'blueprint-book',
      'deconstruction-item',
      'upgrade-item',
      'selection-tool',
    ], (json) => SolidItem.fromJson(this, json));
    fluids = _deserialisePrototypes(dataDumpJson, const [
      'fluid',
    ], (json) => Fluid.fromJson(this, json));
    recipes = _deserialisePrototypes(dataDumpJson, const [
      'recipe',
    ], (json) => Recipe.fromJson(this, json));
    craftingMachines = _deserialisePrototypes(dataDumpJson, const [
      'assembling-machine',
      'rocket-silo',
      'furnace',
    ], (json) => CraftingMachine.fromJson(this, json));
    groups = _deserialisePrototypes(dataDumpJson, const [
      'item-group',
    ], (json) => ItemGroup.fromJson(this, json));
    subgroups = _deserialisePrototypes(dataDumpJson, const [
      'item-subgroup',
    ], (json) => ItemSubgroup.fromJson(this, json));
    qualities = _deserialisePrototypes(dataDumpJson, const [
      'quality',
    ], (json) => Quality.fromJson(this, json));
    surfaces = _deserialisePrototypes(dataDumpJson, const [
      'planet',
      'surface',
    ], (json) => Surface.fromJson(this, json));
    technologies = _deserialisePrototypes(dataDumpJson, const [
      'technology',
    ], (json) => Technology.fromJson(this, json));

    Map<String, List<CraftingMachine>> craftingCatsToMachines = {};
    Map<String, List<Recipe>> craftingCatsToRecipes = {};

    Map<String, List<CraftingMachine>> fuelCatsToMachines = {};
    Map<String, List<SolidItem>> fuelCatsToItems = {};

    for (var item in solidItems.values) {
      for (var fuelCat in item.fuelCategories ?? const []) {
        fuelCatsToItems.update(
          fuelCat,
          (items) => items..add(item),
          ifAbsent: () => [item],
        );
      }
    }

    for (var recipe in recipes.values) {
      for (var craftingCat in recipe.categories) {
        craftingCatsToRecipes.update(
          craftingCat,
          (recipes) => recipes..add(recipe),
          ifAbsent: () => [recipe],
        );
      }
    }

    for (var machine in craftingMachines.values) {
      for (var craftingCat in machine.craftingCategories) {
        craftingCatsToMachines.update(
          craftingCat,
          (machines) => machines..add(machine),
          ifAbsent: () => [machine],
        );
      }

      if (machine.energySource.type == EnergySourceType.burner) {
        for (var fuelCat
            in (machine.energySource as BurnerEnergySource).fuelCategories) {
          fuelCatsToMachines.update(
            fuelCat,
            (machines) => machines..add(machine),
            ifAbsent: () => [machine],
          );
        }
      }
    }

    craftingCatsToMachines.updateAll(
      (_, machines) => List.unmodifiableOf(machines),
    );
    craftingCatsToRecipes.updateAll(
      (_, recipes) => List.unmodifiableOf(recipes),
    );
    fuelCatsToMachines.updateAll(
      (_, machines) => List.unmodifiableOf(machines),
    );
    fuelCatsToItems.updateAll((_, items) => List.unmodifiableOf(items));

    craftingCategoriesToMachines = Map.unmodifiableOf(craftingCatsToMachines);
    craftingCategoriesToRecipes = Map.unmodifiableOf(craftingCatsToRecipes);
    fuelCategoriesToMachines = Map.unmodifiableOf(fuelCategoriesToMachines);
    fuelCategoriesToItems = Map.unmodifiableOf(fuelCategoriesToItems);
  }

  Item? getItem(String name) => solidItems[name] ?? fluids[name];
}

Map<String, T> _deserialisePrototypes<T>(
  Map dataDumpJson,
  Iterable keyList,
  T Function(Map) deserializationFunction,
) {
  Map<String, Map> filteredJsonMap = {};

  for (var key in keyList) {
    filteredJsonMap.addAll((dataDumpJson[key] as Map?)?.cast() ?? const {});
  }

  filteredJsonMap.removeWhere((_, json) => json['parameter'] != true);

  return Map.unmodifiableOf(
    filteredJsonMap.map(
      (key, json) => MapEntry(key, deserializationFunction(json)),
    ),
  );
}
