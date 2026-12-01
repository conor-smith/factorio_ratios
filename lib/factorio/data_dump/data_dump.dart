part 'beacon.dart';
part 'belt.dart';
part 'crafting_machine.dart';
part 'entity.dart';
part 'fluid.dart';
part 'group.dart';
part 'icon.dart';
part 'item.dart';
part 'mining_drill.dart';
part 'module.dart';
part 'offshore_pump.dart';
part 'pump.dart';
part 'quality.dart';
part 'recipe.dart';
part 'resource_entity.dart';
part 'subgroup.dart';
part 'surface.dart';
part 'technology.dart';
part 'wagon.dart';

class DataDump {
  final Map<String, CraftingMachineJson> craftingMachines;
  final Map<String, BeltJson> belts;
  final Map<String, FluidJson> fluids;
  final Map<String, ItemGroupJson> groups;
  final Map<String, ItemJson> items;
  final Map<String, MiningDrillJson> miningDrills;
  final Map<String, OffshorePumpJson> offshorePumps;
  final Map<String, PumpJson> pumps;
  final Map<String, QualityJson> qualities;
  final Map<String, RecipeJson> recipes;
  final Map<String, ResourceEntityJson> resources;
  final Map<String, ItemSubgroupJson> subgroups;
  final Map<String, SurfaceJson> surfaces;
  final Map<String, CargoWagonJson> cargoWagons;
  final Map<String, FluidWagonJson> fluidWagons;

  DataDump.fromJson(Map json)
    : craftingMachines = _deserialiseJsonMaps(json, const [
        'assembling-machine',
        'furnace',
        'rocket-silo',
      ], CraftingMachineJson.fromJson),
      belts = _deserialiseJsonMaps(json, const [
        'transport-belt',
      ], BeltJson.fromJson),
      fluids = _deserialiseJsonMaps(json, const ['fluid'], FluidJson.fromJson),
      groups = _deserialiseJsonMaps(json, const [
        'item-group',
      ], ItemGroupJson.fromJson),
      items = _deserialiseJsonMaps(json, const [
        'ammo',
        'armor',
        'blueprint',
        'blueprint-book',
        'capsule',
        'deconstruction-item',
        'gun',
        'item',
        'item-with-entity-data',
        'module',
        'rail-planner',
        'repair-tool',
        'selection-tool',
        'space-platform-starter-pack',
        'tool',
        'upgrade-item',
      ], ItemJson.fromJson),
      miningDrills = _deserialiseJsonMaps(json, const [
        'mining-drill',
      ], MiningDrillJson.fromJson),
      offshorePumps = _deserialiseJsonMaps(json, const [
        'offshore-pump',
      ], OffshorePumpJson.fromJson),
      pumps = _deserialiseJsonMaps(json, const ['pump'], PumpJson.fromJson),
      qualities = _deserialiseJsonMaps(json, const [
        'quality',
      ], QualityJson.fromJson),
      recipes = _deserialiseJsonMaps(json, const [
        'recipe',
      ], RecipeJson.fromJson),
      resources = _deserialiseJsonMaps(json, const [
        'resource',
      ], ResourceEntityJson.fromJson),
      subgroups = _deserialiseJsonMaps(json, const [
        'item-subgroup',
      ], ItemSubgroupJson.fromJson),
      surfaces = _deserialiseJsonMaps(json, const [
        'surface',
      ], SurfaceJson.fromJson),
      cargoWagons = _deserialiseJsonMaps(json, const [
        'cargo-wagon',
      ], CargoWagonJson.fromJson),
      fluidWagons = _deserialiseJsonMaps(json, const [
        'fluid-wagon',
      ], FluidWagonJson.fromJson);
}

abstract class PrototypeJson {
  final String name;
  final String type;
  final String? order;
  final dynamic localisedName;
  final String? subgroup;
  final bool? hidden;

  PrototypeJson.fromJson(Map json)
    : name = json['name'],
      type = json['type'],
      order = json['order'],
      localisedName = json['localised_name'],
      subgroup = json['subgroup'],
      hidden = json['hidden'];
}

abstract class PrototypeWithIconJson extends PrototypeJson {
  final List<IconDataJson>? icons;
  final String? icon;
  final int? iconSize;

  bool get hasIcon => icons != null || icon != null;

  PrototypeWithIconJson.fromJson(super.json)
    : icons = _deserialiseOrNullObjectList(
        json['icons'],
        IconDataJson.fromJson,
      ),
      icon = json['icon'],
      iconSize = json['icon_size'],
      super.fromJson();
}

Map<String, T> _deserialiseJsonMaps<T extends PrototypeJson>(
  Map json,
  Iterable<String> keySet,
  T Function(Map prototypeJson) deserialiseFunction,
) {
  Map<String, Map> rawMap = {};

  for (var key in keySet) {
    var singleMap = json[key] as Map?;

    if (singleMap != null) {
      rawMap.addAll(singleMap.cast());
    }
  }

  rawMap.removeWhere((_, prototypeJson) => prototypeJson['parameter'] == true);

  return Map.unmodifiableOf(
    rawMap.map((key, value) => MapEntry(key, deserialiseFunction(value))),
  );
}

T? _deserialiseOrNullObject<T>(
  dynamic json,
  T Function(Map objectJson) deserialiseFunction,
) {
  if (json == null) {
    return null;
  } else {
    return deserialiseFunction(json as Map);
  }
}

List<T>? _deserialiseOrNullObjectList<T>(
  dynamic json,
  T Function(Map objectJson) deserialiseFunction,
) {
  if (json is List) {
    return List.unmodifiableOf(json.cast<Map>().map(deserialiseFunction));
  } else {
    return null;
  }
}

List<String>? _deserialiseStringList(dynamic json) {
  if (json is List) {
    return List.unmodifiableOf(json.cast());
  } else {
    return null;
  }
}

Map<String, double>? _deserialiseStringToDoubleMap(dynamic json) {
  if (json is Map) {
    return Map.unmodifiableOf(
      json.cast<String, num>().map(
        (key, value) => MapEntry(key, value.toDouble()),
      ),
    );
  } else {
    return null;
  }
}
