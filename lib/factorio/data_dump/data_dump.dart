import 'package:factorio_ratios/factorio/factorio.dart';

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
part 'pump.dart';
part 'quality.dart';
part 'recipe.dart';
part 'resource_entity.dart';
part 'subgroup.dart';
part 'surface.dart';
part 'technology.dart';
part 'utility_constants.dart';
part 'wagon.dart';

class DataDump {
  final Map<String, BeaconJson> beacons;
  final Map<String, BeltJson> belts;
  final Map<String, CraftingMachineJson> craftingMachines;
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
  final Map<String, PlanetJson> planets;
  final Map<String, TechnologyJson> technologies;
  final Map<String, CargoWagonJson> cargoWagons;
  final Map<String, FluidWagonJson> fluidWagons;

  final UtilityConstantsJson utilityConstants;

  late final List<PrototypeJson> allJsonObjects = List.unmodifiableOf([
    ...beacons.values,
    ...belts.values,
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

  DataDump.fromJson(Map json)
    : beacons = _deserialiseJsonMaps(json, const [
        'beacon',
      ], BeaconJson.fromJson),
      craftingMachines = _deserialiseJsonMaps(json, const [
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
      planets = _deserialiseJsonMaps(json, const [
        'planet',
      ], PlanetJson.fromJson),
      technologies = _deserialiseJsonMaps(json, const [
        'technology',
      ], TechnologyJson.fromJson),
      cargoWagons = _deserialiseJsonMaps(json, const [
        'cargo-wagon',
      ], CargoWagonJson.fromJson),
      fluidWagons = _deserialiseJsonMaps(json, const [
        'fluid-wagon',
      ], FluidWagonJson.fromJson),
      utilityConstants = UtilityConstantsJson.fromJson(
        json['utility-constants']['default'],
      );

  Map<String, dynamic> toJsonWithNulls() {
    Map<String, dynamic> jsonMap = {};

    for (var jsonObject in allJsonObjects) {
      jsonMap.update(
        jsonObject.type,
        (typeMap) => typeMap..[jsonObject.name] = jsonObject.toJson(),
        ifAbsent: () => <String, Map<String, dynamic>>{
          jsonObject.name: jsonObject.toJson(),
        },
      );
    }

    jsonMap['utility-constants'] = {'default': utilityConstants.toJson()};

    return jsonMap;
  }

  Map<String, dynamic> toJson() =>
      _recursivelyRemoveNullsFromMap(toJsonWithNulls());
}

abstract class JsonObject {
  Map<String, dynamic> toJson();
}

abstract class PrototypeJson implements JsonObject {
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

  Map<String, dynamic> _toJson() => {
    'name': name,
    'type': type,
    'order': order,
    'localised_name': localisedName,
    'subgroup': subgroup,
    'hidden': hidden,
  };

  @override
  String toString() => '$type: $name';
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

  @override
  Map<String, dynamic> _toJson() => super._toJson()
    ..addAll({
      'icons': icons
          ?.map((iconData) => iconData.toJson())
          .toList(growable: false),
      'icon': icon,
      'icon_size': iconSize,
    });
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
    rawMap.map((key, value) {
      try {
        return MapEntry(key, deserialiseFunction(value));
      } catch (e, st) {
        throw FactorioException.withCause(
          'Encountered exception when deserialising data dump json for object ${value['name']} of type ${value['type']}',
          e,
          st,
        );
      }
    }),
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

Map<String, dynamic> _recursivelyRemoveNullsFromMap(
  Map<String, dynamic> toUpdate,
) {
  _removeNulls(toUpdate);

  return toUpdate;
}

void _removeNulls(dynamic toUpdate) {
  if (toUpdate is Map) {
    toUpdate.removeWhere((_, value) => value == null);

    for (var subValue in toUpdate.values) {
      _removeNulls(subValue);
    }
  } else if (toUpdate is List) {
    for (var item in toUpdate) {
      _removeNulls(item);
    }
  }
}
