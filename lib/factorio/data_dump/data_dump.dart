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

class PrototypeJson {
  final String name;
  final String type;
  final String? order;
  final dynamic localisedName;
  final String? subgroup;

  PrototypeJson.fromJson(Map json)
    : name = json['name'],
      type = json['type'],
      order = json['order'],
      localisedName = json['localised_name'],
      subgroup = json['subgroup'];
}

class PrototypeWithIconJson extends PrototypeJson {
  final List<IconDataJson>? icons;
  final String? icon;
  final int? iconSize;

  PrototypeWithIconJson.fromJson(super.json)
    : icons = _deserialiseOrNullObjectList(
        json['icons'],
        IconDataJson.fromJson,
      ),
      icon = json['icon'],
      iconSize = json['icon_size'],
      super.fromJson();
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
  if (json! is List) {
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
