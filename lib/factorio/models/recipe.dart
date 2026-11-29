// part of 'models.dart';

// class Recipe extends PrototypeWithIcon {
//   @override
//   final RecipeJson internalJson;

//   // Delegated fields
//   // final List<String> categories;

//   double get energyRequired => internalJson.energyRequired;
//   double get emissionsMultiplier => internalJson.emissionsMultiplier;
//   double get maximumProductivity => internalJson.maximumProductivity;

//   bool get enabled => internalJson.enabled;
//   bool get hideFromStats => internalJson.hideFromStats;

//   List<SurfaceCondition>? get surfaceConditions =>
//       internalJson.surfaceConditions;

//   bool get allowConsumption => internalJson.allowConsumption;
//   bool get allowSpeed => internalJson.allowSpeed;
//   bool get allowProductivity => internalJson.allowProductivity;
//   bool get allowPollution => internalJson.allowPollution;
//   bool get allowQuality => internalJson.allowQuality;

//   bool get canSetQuality => internalJson.canSetQuality;

//   // Late fields
//   late final List<RecipeIngredientJson> ingredients;
//   late final List<RecipeProductJson> results;

//   late final List<String>? allowedModuleCategories;

//   late final String? mainProduct;

//   Recipe({required super.database, required this.internalJson});
// }

// abstract class RecipeIngredient {
//   RecipeIngredientJson get _internalJson;
//   Item get item;

//   String get type => _internalJson.type;
//   double get amount => _internalJson.amount;
//   double get ignoredByStats => _internalJson.ignoredByStats;
// }

// class RecipeItemIngredient extends RecipeIngredient {
//   @override
//   final RecipeItemIngredientJson _internalJson;

//   @override
//   final SolidItem item;

//   final Quality? qualityMin;
//   final Quality? qualityMax;

//   int get qualityChange => _internalJson.qualityChange;
//   double get spoilWeight => _internalJson.spoilWeight;

//   RecipeItemIngredient({
//     required FactorioDatabase database,
//     required this._internalJson,
//   }) : item = database.items[_internalJson.name]!,
//        qualityMin = database.qualities[_internalJson.qualityMin],
//        qualityMax = database.qualities[_internalJson.qualityMax];
// }

// class RecipeFluidIngredient extends RecipeIngredient {
//   @override
//   final RecipeFluidIngredientJson _internalJson;

//   @override
//   final Fluid item;

//   double? get temperature => _internalJson.temperature;
//   double? get minimumTemperature => _internalJson.minimumTemperature;
//   double? get maximumTemperature => _internalJson.maximumTemperature;

//   RecipeFluidIngredient({
//     required FactorioDatabase database,
//     required this._internalJson,
//   }) : item = database.fluids[_internalJson.name]!;
// }

// abstract class RecipeProduct {
//   RecipeProductJson get _internalJson;

//   Item get item;

//   String get type => _internalJson.type;

//   double? get amount => _internalJson.amount;
//   double? get amountMin => _internalJson.amountMin;
//   double? get amountMax => _internalJson.amountMax;

//   double get ignoredByStats => _internalJson.ignoredByStats;
//   double get ignoredByProductivity => _internalJson.ignoredByProductivity;

//   double get independentProbability => _internalJson.independentProbability;
//   SharedProbability get sharedProbability => _internalJson.sharedProbability;
// }

// abstract class RecipeItemProduct extends RecipeProduct {
//   // @override
//   // final RecipeItemProductJson _internalJson;

//   // @override
//   // final SolidItem item;

//   // final Quality? qualityMin;
//   // final Quality? qualityMax;

//   // double get extraCountFraction => _internalJson.;
//   // double get percentSpoiled => _internalJson.;
//   // bool get alwaysFresh => _internalJson.;
//   // bool get resetFreshnessOnCraft => _internalJson.;

//   // final int qualityChange;
//   // final bool affectedByQuality;
// }
