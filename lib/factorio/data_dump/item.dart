part of 'data_dump.dart';

abstract class ItemJson extends PrototypeWithIcon {
  // Json fields
  final bool hidden;

  // Hidden json fields
  final String _fuelValueString;

  // Calculated fields
  final double fuelValue;

  ItemJson._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.subgroupName,
    required super.icon,
    required bool? hidden,
    required String? fuelValueString,
    required double? fuelValue,
  }) : hidden = hidden ?? false,
       _fuelValueString = fuelValueString ?? '0J',
       fuelValue = fuelValue ?? 0,
       super._();
}

class SolidItem extends ItemJson {
  // Json fields
  final int stackSize;

  final String placeResult;

  final List<String>? fuelCategories;

  final int spoilQualityChange;

  final int spoilTicks;
  final bool qualityAffectsSpoilTicks;

  final double fuelEmissionsMultiplier;

  final bool labIgnoresSpoilPercent;
  final double scienceCapacity;

  // hidden json fields
  final double? _jsonWeight;

  final String _jsonBurntResult;
  final String? _jsonSpoilResult;
  final String? _jsonSpoilQualityMin;
  final String? _jsonSpoilQualityMax;

  final List<String>? _jsonRocketLaunchProducts;

  SolidItem._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.subgroupName,
    required super.localisedName,
    required super.icon,
    required super.hidden,
    required super.fuelValueString,
    required this.stackSize,
    required String? placeResult,
    required List<String>? fuelCategories,
    required String? burntResult,
    required this._jsonSpoilResult,
    required this._jsonSpoilQualityMin,
    required this._jsonSpoilQualityMax,
    required int? spoilQualityChange,
    required int? spoilTicks,
    required bool? qualityAffectsSpoilTicks,
    required double? fuelEmissionsMultiplier,
    required this._jsonWeight,
    required List<String>? rocketLaunchProducts,
    required bool? labIgnoresSpoilPercent,
    required double? scienceCapacity,
    required super.fuelValue,
  }) : placeResult = placeResult ?? '',
       fuelCategories = _unmodifiableOrNullList(fuelCategories),
       _jsonBurntResult = burntResult ?? '',
       spoilQualityChange = spoilQualityChange ?? 0,
       spoilTicks = spoilTicks ?? 0,
       qualityAffectsSpoilTicks = qualityAffectsSpoilTicks ?? true,
       fuelEmissionsMultiplier = fuelEmissionsMultiplier ?? 1,
       _jsonRocketLaunchProducts = _unmodifiableOrNullList(
         rocketLaunchProducts,
       ),
       labIgnoresSpoilPercent = labIgnoresSpoilPercent ?? false,
       scienceCapacity = scienceCapacity ?? 1,
       super._();

  factory SolidItem.fromJson(Database database, Map json) {
    String? fuelValueString = json['fuel_value'];
    double? fuelValue = _convertStringToEnergy(fuelValueString);

    return SolidItem._(
      database: database,
      name: json['name'],
      type: json['type'],
      order: json['order'],
      subgroupName: json['subgroup'],
      localisedName: json['localised_name'],
      icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
      hidden: json['hidden'],
      stackSize: json['stack_size'],
      placeResult: json['place_result'],
      fuelCategories: json['fuel_categories']?.cast<String>(),
      burntResult: json['burnt_result'],
      jsonSpoilResult: json['spoil_result'],
      jsonSpoilQualityMin: json['spoil_quality_min'],
      jsonSpoilQualityMax: json['spoil_quality_max'],
      spoilQualityChange: json['spoil_quality_change'],
      spoilTicks: json['spoil_ticks'],
      qualityAffectsSpoilTicks: json['quality_affects_spoil_ticks'],
      fuelValueString: fuelValueString,
      fuelEmissionsMultiplier: json['fuel_emissions_multiplier']?.toDouble(),
      jsonWeight: json['weight']?.toDouble(),
      rocketLaunchProducts: json['rocket_launch_products'],
      labIgnoresSpoilPercent: json['lab_ignores_spoil_percent'],
      scienceCapacity: json['science_capacity'],
      fuelValue: fuelValue,
    );
  }
}

class Fluid extends ItemJson {
  // Json fields
  final double defaultTemperature;
  final double maxTemperature;
  final String heatCapacity;
  final double emissionsMultiplier;

  // Hidden json fields
  final _JsonSpentFluidSpecification? _jsonSpentFluid;

  Fluid._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.subgroupName,
    required super.localisedName,
    required super.icon,
    required super.fuelValueString,
    required super.hidden,
    required this.defaultTemperature,
    required double? maxTemperature,
    required String? heatCapacity,
    required double? emissionsMultiplier,
    required this._jsonSpentFluid,
    required super.fuelValue,
  }) : maxTemperature = maxTemperature ?? defaultTemperature,
       heatCapacity = heatCapacity ?? '1kJ',
       emissionsMultiplier = emissionsMultiplier ?? 1,
       super._();

  factory Fluid.fromJson(Database database, Map json) {
    Map? spentFluidJson = json['spent_fluid'];
    var spentFluid = spentFluidJson != null
        ? _JsonSpentFluidSpecification.fromJson(spentFluidJson)
        : null;

    String? fuelValueString = json['fuel_value'];
    double? fuelValue = _convertStringToEnergy(fuelValueString);

    return Fluid._(
      database: database,
      name: json['name'],
      type: json['type'],
      order: json['order'],
      subgroupName: json['subgroup'],
      localisedName: json['localised_name'],
      icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
      hidden: json['hidden'],
      defaultTemperature: json['default_temperature'].toDouble(),
      maxTemperature: json['max_temperature']?.toDouble(),
      heatCapacity: json['heat_capacity'],
      fuelValueString: fuelValueString,
      emissionsMultiplier: json['emissions_multiplier']?.toDouble(),
      jsonSpentFluid: spentFluid,
      fuelValue: fuelValue,
    );
  }
}
