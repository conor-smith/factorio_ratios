import 'package:factorio_ratios/factorio/factorio.dart';
import 'package:factorio_ratios/utility/collections.dart';

part 'crafting_machine.dart';
part 'database.dart';
part 'group.dart';
part 'icon.dart';
part 'item.dart';
part 'quality.dart';
part 'recipe.dart';
part 'subgroup.dart';
part 'surface.dart';
part 'technology.dart';

const Map<String, double> _multipliers = {
  "k": 1.0e3,
  "M": 1.0e6,
  "G": 1.0e9,
  "T": 1.0e12,
  "P": 1.0e15,
  "E": 1.0e18,
  "Z": 1.0e21,
  "Y": 1.0e24,
  "R": 1.0e27,
  "Q": 1.0e30,
};

abstract class Prototype implements Comparable<Prototype> {
  final Database _database;

  // Json fields

  final String name;
  final String type;
  final String order;

  final dynamic localisedName;

  // Hidden json fields
  final String? _jsonSubgroup;

  // Late fields
  late final ItemSubgroup? subgroup = _getSubgroup();

  Prototype.fromJson(this._database, Map json)
    : name = json['name'],
      type = json['type'],
      order = json['order'] ?? '',
      localisedName = _unmodifiableLocalisedString(json['localised_name']),
      _jsonSubgroup = json['subgroup'];

  Prototype._({
    required this._database,
    required this.name,
    required this.type,
    required String? order,
    required dynamic localisedName,
    required this._jsonSubgroup,
  }) : order = order ?? '',
       localisedName = _unmodifiableLocalisedString(localisedName);

  ItemSubgroup? _getSubgroup() => _database.subgroups[_jsonSubgroup];

  @override
  int compareTo(Prototype other) {
    var orderCompare = order.compareTo(other.order);

    if (orderCompare == 0) {
      return name.compareTo(name);
    } else {
      return orderCompare;
    }
  }

  @override
  String toString() => name;
}

// Not technically a factorio type, but helpful for this use case
abstract class PrototypeWithIcon extends Prototype {
  final Icon? icon;

  PrototypeWithIcon.fromJson(
    super._database,
    super.json, {
    double expectedSize = ExpectedIconSize.other,
  }) : icon = Icon.fromTopLevelJson(json, expectedSize),
       super.fromJson();

  PrototypeWithIcon._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.jsonSubgroup,
    required this.icon,
  }) : super._();
}

class _JsonSpentFluidSpecification {
  // Json fields
  final String name;
  final double amount;
  final double temperature;

  _JsonSpentFluidSpecification._({
    required this.name,
    required double? amount,
    required double? temperature,
  }) : amount = amount ?? 1,
       temperature = temperature ?? 0;

  factory _JsonSpentFluidSpecification.fromJson(Map json) =>
      _JsonSpentFluidSpecification._(
        name: json['name'],
        amount: json['amount']?.toDouble(),
        temperature: json['temperature']?.toDouble(),
      );
}

// TODO
class SpentFluidSpecification {
  final Fluid fluid;
  final double amount;
  final double temperature;

  SpentFluidSpecification._(
    Database database,
    _JsonSpentFluidSpecification jsonSpec,
  ) : fluid = database.fluids[jsonSpec.name]!,
      amount = jsonSpec.amount,
      temperature = jsonSpec.temperature;
}

List<T>? _unmodifiableOrNullList<T>(Iterable<T>? list) =>
    list != null ? List.unmodifiableOf(list) : null;

Map<K, V>? _unmodifiableOrNullMap<K, V>(Map<K, V>? map) =>
    map != null ? Map.unmodifiableOf(map) : null;

Map<String, double>? _parseStringDoubleMap(Map? map) =>
    map?.map((key, value) => MapEntry(key, value.toDouble()));

// LocalisedString can be null, String, or List<dynamic>
// Lists may contain Strings, or lists
// This function recursively makes all internal lists unmodifiable
dynamic _unmodifiableLocalisedString(dynamic localisedString) {
  if (localisedString is List) {
    localisedString = List.unmodifiable(
      localisedString.map(_unmodifiableLocalisedString),
    );
  }

  return localisedString;
}

double? _convertStringToEnergy(String? energyUsage) {
  if (energyUsage == null) {
    return null;
  }

  String multiplier = energyUsage.substring(
    energyUsage.length - 2,
    energyUsage.length - 1,
  );

  if (_multipliers.containsKey(multiplier)) {
    return double.parse(energyUsage.substring(0, energyUsage.length - 2)) *
        _multipliers[multiplier]!;
  } else {
    return double.parse(energyUsage.substring(0, energyUsage.length - 1));
  }
}

T? _deserialiseOrNull<T>(
  Map json,
  String key,
  T Function(dynamic json) deserialiseFunction,
) {
  var toDeserialise = json[key];

  if (toDeserialise == null) {
    return null;
  } else {
    return deserialiseFunction(toDeserialise);
  }
}
