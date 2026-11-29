// part of 'models.dart';

// class CraftingMachine extends PrototypeWithIcon {
//   @override
//   final CraftingMachineJson internalJson;

//   // Delegated fields
//   bool get qualityAffectsEnergyUsage => internalJson.qualityAffectsEnergyUsage;
//   double get craftingSpeed => internalJson.craftingSpeed;
//   List<String> get craftingCategories => internalJson.craftingCategories;
//   CraftingMachineEnergySource get energySource => internalJson.energySource;
//   EffectReceiver? get effectReceiver => internalJson.effectReceiver;
//   int get moduleSlots => internalJson.moduleSlots;
//   bool get qualityAffectsModuleSlots => internalJson.qualityAffectsModuleSlots;

//   List<String> get allowedEffects => internalJson.allowedEffects;

//   // Calculated fields
//   final double energyConsumption;

//   // Late fields
//   late final List<String> allowedModuleCategories =
//       _getAllowedModuleCategories();

//   late final Map<Quality, double> craftingSpeedQualityMultiplier =
//       _getQualityMap(internalJson.craftingSpeedQualityMultiplier);
//   late final Map<Quality, int> moduleSlotsQualityBonus = _getQualityMap(
//     internalJson.moduleSlotsQualityBonus,
//   );
//   late final Map<Quality, double> energyUsageQualityMultiplier = _getQualityMap(
//     internalJson.energyUsageQualityMultiplier,
//   );

//   CraftingMachine({required super.database, required this.internalJson})
//     : energyConsumption = _convertStringToEnergy(
//         internalJson._energyUsageString,
//       );

//   List<String> _getAllowedModuleCategories() =>
//       internalJson.allowedModuleCategories ?? _database.allModuleCategories;

//   Map<Quality, T> _getQualityMap<T>(Map<String, T>? qualityNameMap) =>
//       Map.unmodifiableOf(
//         (qualityNameMap ?? const {}).map(
//           (qualityName, value) =>
//               MapEntry(_database.qualities[qualityName]!, value),
//         ),
//       );
// }
