part of 'data_dump.dart';

class Database {
  late final Map<String, SolidItemJson> solidItems;
  late final Map<String, FluidJson> fluids;
  late final Map<String, RecipeJson> recipes;
  late final Map<String, CraftingMachineJson> craftingMachines;
  late final Map<String, ItemGroupJson> groups;
  late final Map<String, ItemSubgroupJson> subgroups;
  late final Map<String, QualityJson> qualities;
  late final Map<String, SurfaceJson> surfaces;
  late final Map<String, TechnologyJson> technologies;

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
    ], (json) => SolidItemJson.fromJson(this, json));
    fluids = _deserialisePrototypes(dataDumpJson, const [
      'fluid',
    ], (json) => FluidJson.fromJson(this, json));
    recipes = _deserialisePrototypes(dataDumpJson, const [
      'recipe',
    ], (json) => RecipeJson.fromJson(this, json));
    craftingMachines = _deserialisePrototypes(dataDumpJson, const [
      'assembling-machine',
      'rocket-silo',
      'furnace',
    ], (json) => CraftingMachineJson.fromJson(this, json));
    groups = _deserialisePrototypes(dataDumpJson, const [
      'item-group',
    ], (json) => ItemGroupJson.fromJson(this, json));
    subgroups = _deserialisePrototypes(dataDumpJson, const [
      'item-subgroup',
    ], (json) => ItemSubgroupJson.fromJson(this, json));
    qualities = _deserialisePrototypes(dataDumpJson, const [
      'quality',
    ], (json) => QualityJson.fromJson(this, json));
    surfaces = _deserialisePrototypes(dataDumpJson, const [
      'planet',
      'surface',
    ], (json) => SurfaceJson.fromJson(this, json));
    technologies = _deserialisePrototypes(dataDumpJson, const [
      'technology',
    ], (json) => TechnologyJson.fromJson(this, json));
  }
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
