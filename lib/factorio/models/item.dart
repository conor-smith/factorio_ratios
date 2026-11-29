// part of 'models.dart';

// abstract class Item extends PrototypeWithIcon {
//   @override
//   ItemJson get internalJson;

//   // Delegated fields
//   bool get hidden => internalJson.hidden;

//   // Calculated fields
//   final double fuelValue;

//   Item({required super.database, required ItemJson internalJson})
//     : fuelValue = _convertStringToEnergy(internalJson._fuelValueString);
// }

// class SolidItem extends Item {
//   @override
//   final SolidItemJson internalJson;

//   // Delegated fields
//   int get stackSize => internalJson.stackSize;

//   List<String>? get fuelCategories => internalJson.fuelCategories;

//   int get spoilQualityChange => internalJson.spoilQualityChange;

//   int get spoilTicks => internalJson.spoilTicks;
//   bool get qualityAffectsSpoilTicks => internalJson.qualityAffectsSpoilTicks;

//   double get fuelEmissionsMultiplier => internalJson.fuelEmissionsMultiplier;

//   bool get labIgnoresSpoilPercent => internalJson.labIgnoresSpoilPercent;
//   double get scienceCapacity => internalJson.scienceCapacity;

//   // Late fields
//   late final CraftingMachine? placeAsCraftingMachine =
//       _getPlaceAsCraftingMachine();

//   late final SolidItem? burntResult = _getBurntResult();
//   late final SolidItem? spoilResult = _getSpoilResult();
//   late final Quality? spoilQualityMin = _getSpoilQualityMin();
//   late final Quality? spoilQualityMax = _getSpoilQualityMax();

//   late final double weight = _getWeight();

//   late final List<RecipeItemProduct> rocketLaunchProducts =
//       _getRocketLaunchProducts();

//   SolidItem({
//     required super.database,
//     required SolidItemJson super.internalJson,
//   }) : internalJson = internalJson;

//   CraftingMachine? _getPlaceAsCraftingMachine() =>
//       _database.craftingMachines[internalJson.placeResult];

//   SolidItem? _getBurntResult() =>
//       _database.items[internalJson._jsonBurntResult];
//   SolidItem? _getSpoilResult() => _database.items[internalJson.spoilResult];
//   Quality? _getSpoilQualityMin() =>
//       _database.qualities[internalJson.spoilQualityMin];
//   Quality? _getSpoilQualityMax() =>
//       _database.qualities[internalJson.spoilQualityMax];

//   double _getWeight() => internalJson._jsonWeight ?? _database.defaultWeight;

//   List<RecipeItemProduct> _getRocketLaunchProducts() =>
//       throw UnimplementedError(); // TODO
// }

// class Fluid extends Item {
//   @override
//   final FluidJson internalJson;

//   // Delegated fields
//   double get defaultTemperature => internalJson.defaultTemperature;
//   double get maxTemperature => internalJson.maxTemperature;
//   String get heatCapacity => internalJson.heatCapacity;
//   double get emissionsMultiplier => internalJson.emissionsMultiplier;
//   SpentFluidSpecification? get spentFluid => internalJson.spentFluid;

//   Fluid({required super.database, required FluidJson super.internalJson})
//     : internalJson = internalJson;
// }
