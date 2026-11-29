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
