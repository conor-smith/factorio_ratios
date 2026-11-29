part of 'data_dump.dart';

class Database {
  final Map<String, SolidItemJson> solidItems;
  final Map<String, FluidJson> fluid;
  final Map<String, RecipeJson> recipes;
  final Map<String, CraftingMachineJson> craftingMachines;
  final Map<String, ItemGroupJson> groups;
  final Map<String, ItemSubgroupJson> subgroups;
  final Map<String, QualityJson> qualities;
  final Map<String, SurfaceJson> surfaces;
  final Map<String, TechnologyJson> technologies;

  Database._({
    required Map<String, SolidItemJson> solidItems,
    required Map<String, FluidJson> fluids,
    required Map<String, RecipeJson> recipes,
    required Map<String, CraftingMachineJson> craftingMachines,
    required Map<String, ItemGroupJson> groups,
    required Map<String, ItemSubgroupJson> subgroups,
    required Map<String, QualityJson> qualities,
    required Map<String, SurfaceJson> surfaces,
    required Map<String, TechnologyJson> technologies,
  }) : solidItems = Map.unmodifiableOf(solidItems),
       fluid = Map.unmodifiableOf(fluids),
       recipes = Map.unmodifiableOf(recipes),
       craftingMachines = Map.unmodifiableOf(craftingMachines),
       groups = Map.unmodifiableOf(groups),
       subgroups = Map.unmodifiableOf(subgroups),
       qualities = Map.unmodifiableOf(qualities),
       surfaces = Map.unmodifiableOf(surfaces),
       technologies = Map.unmodifiableOf(technologies);

  Database.fromJson(Map dataDumpJson)
    : this._(
        solidItems: _deserialisePrototypes(dataDumpJson, const [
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
        ], SolidItemJson.fromJson),
        fluids: _deserialisePrototypes(dataDumpJson, const [
          'fluid',
        ], FluidJson.fromJson),
        recipes: _deserialisePrototypes(dataDumpJson, const [
          'recipe',
        ], RecipeJson.fromJson),
        craftingMachines: _deserialisePrototypes(dataDumpJson, const [
          'assembling-machine',
          'rocket-silo',
          'furnace',
        ], CraftingMachineJson.fromJson),
        groups: _deserialisePrototypes(dataDumpJson, const [
          'item-group',
        ], ItemGroupJson.fromJson),
        subgroups: _deserialisePrototypes(dataDumpJson, const [
          'item-subgroup',
        ], ItemSubgroupJson.fromJson),
        qualities: _deserialisePrototypes(dataDumpJson, const [
          'quality',
        ], QualityJson.fromJson),
        surfaces: _deserialisePrototypes(dataDumpJson, const [
          'planet',
          'surface',
        ], SurfaceJson.fromJson),
        technologies: _deserialisePrototypes(dataDumpJson, const [
          'technology',
        ], TechnologyJson.fromJson),
      );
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

  return filteredJsonMap.map(
    (key, json) => MapEntry(key, deserializationFunction(json)),
  );
}
