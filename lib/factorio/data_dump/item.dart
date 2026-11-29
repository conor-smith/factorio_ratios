part of 'data_dump.dart';

abstract class Item extends PrototypeWithIcon {
  // Json fields
  final bool hidden;

  // Hidden json fields
  final String _jsonFuelValue;

  // Calculated fields
  final double fuelValue;

  // Late fields
  late final List<Recipe> producedByCrafting = _getProducedByCrafting();
  late final List<Recipe> consumedByCrafting = _getConsumedByCrafting();

  Item._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.localisedName,
    required super.jsonSubgroup,
    required super.icon,
    required bool? hidden,
    required String? jsonFuelValue,
    required double? fuelValue,
  }) : hidden = hidden ?? false,
       _jsonFuelValue = jsonFuelValue ?? '0J',
       fuelValue = fuelValue ?? 0,
       super._();

  List<Recipe> _getProducedByCrafting() => List.unmodifiableOf(
    _database.recipes.values.where(
      (recipe) =>
          recipe.results.where((result) => result.item == this).isNotEmpty,
    ),
  );
  List<Recipe> _getConsumedByCrafting() => List.unmodifiableOf(
    _database.recipes.values.where(
      (recipe) => recipe.ingredients
          .where((ingredient) => ingredient.item == this)
          .isNotEmpty,
    ),
  );
}

class SolidItem extends Item {
  // Json fields
  final int stackSize;

  final List<String>? fuelCategories;

  final int spoilQualityChange;

  final int spoilTicks;
  final bool qualityAffectsSpoilTicks;

  final double fuelEmissionsMultiplier;

  final bool labIgnoresSpoilPercent;
  final double scienceCapacity;

  // Hidden json fields
  final String _jsonPlaceResult;

  final double? _jsonWeight;

  final String _jsonBurntResult;
  final String? _jsonSpoilResult;
  final String? _jsonSpoilQualityMin;
  final String? _jsonSpoilQualityMax;

  final List<_JsonRecipeItemProduct>? _jsonRocketLaunchProducts;

  // Late fields
  late final CraftingMachine? placeAsCraftingMachine =
      _getPlaceAsCraftingMachine();

  late final double weight = _getWeight();

  late final SolidItem? burntResult = _getBurntResult();
  late final SolidItem? spoilResult = _getSpoilResult();
  late final Quality? spoilQualityMin = _getSpoilQualityMin();
  late final Quality? spoilQualityMax = _getSpoilQualityMax();

  late final List<RecipeItemProduct> rocketLaunchProducts =
      _getRocketLaunchProducts();

  late final List<SolidItem> producedByBurning = _getProducedByBurning();
  late final List<SolidItem> producedBySpoiling = _getProducedBySpoiling();

  SolidItem._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.jsonSubgroup,
    required super.localisedName,
    required super.icon,
    required super.hidden,
    required super.jsonFuelValue,
    required this.stackSize,
    required String? jsonPlaceResult,
    required Iterable<String>? fuelCategories,
    required String? jsonBurntResult,
    required this._jsonSpoilResult,
    required this._jsonSpoilQualityMin,
    required this._jsonSpoilQualityMax,
    required int? spoilQualityChange,
    required int? spoilTicks,
    required bool? qualityAffectsSpoilTicks,
    required double? fuelEmissionsMultiplier,
    required this._jsonWeight,
    required Iterable<_JsonRecipeItemProduct>? jsonRocketLaunchProducts,
    required bool? labIgnoresSpoilPercent,
    required double? scienceCapacity,
    required super.fuelValue,
  }) : _jsonPlaceResult = jsonPlaceResult ?? '',
       fuelCategories = _unmodifiableOrNullList(fuelCategories),
       _jsonBurntResult = jsonBurntResult ?? '',
       spoilQualityChange = spoilQualityChange ?? 0,
       spoilTicks = spoilTicks ?? 0,
       qualityAffectsSpoilTicks = qualityAffectsSpoilTicks ?? true,
       fuelEmissionsMultiplier = fuelEmissionsMultiplier ?? 1,
       _jsonRocketLaunchProducts = _unmodifiableOrNullList(
         jsonRocketLaunchProducts,
       ),
       labIgnoresSpoilPercent = labIgnoresSpoilPercent ?? false,
       scienceCapacity = scienceCapacity ?? 1,
       super._();

  factory SolidItem.fromJson(Database database, Map json) {
    String? fuelValueString = json['fuel_value'];
    double? fuelValue = _convertStringToEnergy(fuelValueString);

    Iterable<_JsonRecipeItemProduct>? rocketLaunchProducts;
    List? rocketLaunchProductsJson = json['rocket_launch_products'];
    if (rocketLaunchProductsJson != null) {
      rocketLaunchProducts = rocketLaunchProductsJson.cast<Map>().map(
        _JsonRecipeItemProduct.fromJson,
      );
    }

    return SolidItem._(
      database: database,
      name: json['name'],
      type: json['type'],
      order: json['order'],
      jsonSubgroup: json['subgroup'],
      localisedName: json['localised_name'],
      icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
      hidden: json['hidden'],
      stackSize: json['stack_size'],
      jsonPlaceResult: json['place_result'],
      fuelCategories: json['fuel_categories']?.cast<String>(),
      jsonBurntResult: json['burnt_result'],
      jsonSpoilResult: json['spoil_result'],
      jsonSpoilQualityMin: json['spoil_quality_min'],
      jsonSpoilQualityMax: json['spoil_quality_max'],
      spoilQualityChange: json['spoil_quality_change'],
      spoilTicks: json['spoil_ticks'],
      qualityAffectsSpoilTicks: json['quality_affects_spoil_ticks'],
      jsonFuelValue: fuelValueString,
      fuelEmissionsMultiplier: json['fuel_emissions_multiplier']?.toDouble(),
      jsonWeight: json['weight']?.toDouble(),
      jsonRocketLaunchProducts: rocketLaunchProducts,
      labIgnoresSpoilPercent: json['lab_ignores_spoil_percent'],
      scienceCapacity: json['science_capacity'],
      fuelValue: fuelValue,
    );
  }

  double _getWeight() {
    if (_jsonWeight != null) {
      return _jsonWeight;
    } else {
      throw UnimplementedError();
    }
  }

  CraftingMachine? _getPlaceAsCraftingMachine() =>
      _database.craftingMachines[_jsonPlaceResult];

  SolidItem? _getBurntResult() => _database.solidItems[_jsonBurntResult];
  SolidItem? _getSpoilResult() => _database.solidItems[_jsonSpoilResult];
  Quality? _getSpoilQualityMin() => _database.qualities[_jsonSpoilQualityMin];
  Quality? _getSpoilQualityMax() => _database.qualities[_jsonSpoilQualityMax];

  List<RecipeItemProduct> _getRocketLaunchProducts() => List.unmodifiableOf(
    (_jsonRocketLaunchProducts ?? const []).map(
      (product) => RecipeItemProduct._(_database, product),
    ),
  );

  List<SolidItem> _getProducedByBurning() => List.unmodifiableOf(
    _database.solidItems.values.where((item) => item.burntResult == this),
  );
  List<SolidItem> _getProducedBySpoiling() => List.unmodifiableOf(
    _database.solidItems.values.where((item) => item.spoilResult == this),
  );
}

class Fluid extends Item {
  // Json fields
  final double defaultTemperature;
  final double maxTemperature;
  final String heatCapacity;
  final double emissionsMultiplier;

  // Hidden json fields
  final _JsonSpentFluidSpecification? _jsonSpentFluid;

  // Late fields
  late final SpentFluidSpecification? spentFluid = _getSpentFluid();

  late final List<Fluid> producedBySpending = _getProducedBySpending();
  late final List<CraftingMachine> producedByFueling = _getProducedByFueling();

  Fluid._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required super.jsonSubgroup,
    required super.localisedName,
    required super.icon,
    required super.jsonFuelValue,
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
      jsonSubgroup: json['subgroup'],
      localisedName: json['localised_name'],
      icon: Icon.fromTopLevelJson(json, ExpectedIconSize.other),
      hidden: json['hidden'],
      defaultTemperature: json['default_temperature'].toDouble(),
      maxTemperature: json['max_temperature']?.toDouble(),
      heatCapacity: json['heat_capacity'],
      jsonFuelValue: fuelValueString,
      emissionsMultiplier: json['emissions_multiplier']?.toDouble(),
      jsonSpentFluid: spentFluid,
      fuelValue: fuelValue,
    );
  }

  SpentFluidSpecification? _getSpentFluid() => _jsonSpentFluid != null
      ? SpentFluidSpecification._(_database, _jsonSpentFluid)
      : null;

  List<Fluid> _getProducedBySpending() => List.unmodifiableOf(
    _database.fluids.values.where((fluid) => fluid.spentFluid?.fluid == this),
  );

  List<CraftingMachine> _getProducedByFueling() => List.unmodifiableOf(
    _database.craftingMachines.values.where(
      (machine) => machine.fluidEnergySourceSpentFluid?.fluid == this,
    ),
  );
}
