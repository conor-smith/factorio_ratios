import 'package:factorio_ratios/factorio/data_dump/data_dump.dart';
import 'package:factorio_ratios/factorio/factorio.dart';
import 'package:factorio_ratios/utility/collections.dart';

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
part 'subroup.dart';
part 'surface.dart';
part 'technology.dart';
part 'wagon.dart';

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

class Database {
  final Map<String, ItemSubgroup> subgroups = {};

  List<String> get allModuleCategories => throw UnimplementedError();
}

abstract class Prototype {
  PrototypeJson get _json;

  // Delegated fields
  String get type => _json.type;
  String get name => _json.name;
  String get order => _json.order ?? '';
  bool get hidden => _json.hidden ?? false;

  // Late fields
  ItemSubgroup? get subgroup => _subgroup;

  late final ItemSubgroup? _subgroup;
}

abstract class PrototypeWithIcon extends Prototype {
  @override
  PrototypeWithIconJson get _json;

  final Icon icon;

  PrototypeWithIcon.fromJsonObject(
    PrototypeWithIconJson json, {
    ExpectedIconSize expectedIconSize = ExpectedIconSize.other,
  }) : icon = Icon.fromJsonObject(json, expectedIconSize);
}

mixin Craftable on PrototypeWithIcon {
  List<Recipe> get consumedBy => _consumedBy;
  List<Recipe> get producedBy => _producedBy;

  List<Recipe> get _consumedBy;
  List<Recipe> get _producedBy;

  set _consumedBy(List<Recipe> recipeList);
  set _producedBy(List<Recipe> recipeList);
}

enum EffectType {
  speed,
  productivity,
  consumption,
  pollution,
  quality;

  EffectType fromJsonString(String jsonString) => switch (jsonString) {
    'speed' => EffectType.speed,
    'productivity' => EffectType.productivity,
    'consumption' => EffectType.consumption,
    'pollution' => EffectType.pollution,
    'quality' => EffectType.quality,
    _ => throw FactorioException('$jsonString is not a recognised effect type'),
  };
}

double _convertStringToEnergy(String? energyUsage) {
  if (energyUsage == null) {
    return 0;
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
