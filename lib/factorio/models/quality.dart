// part of 'models.dart';

// class Quality extends PrototypeWithIcon {
//   @override
//   final QualityJson internalJson;

//   // Delegating fields
//   int get level => internalJson.level;

//   double get nextProbability => internalJson.nextProbability;
//   double get chainProbability => internalJson.chainProbability;

//   double get previousProbability => internalJson.previousProbability;
//   double get previousChainProbability => internalJson.previousChainProbability;

//   double get sciencePackDrainMultiplier =>
//       internalJson.sciencePackDrainMultiplier;
//   double get defaultMultiplier => internalJson.defaultMultiplier;
//   double get inserterSpeedMultiplier => internalJson.insterterSpeedMultiplier;
//   double get fluidWagonCapacityMultiplier =>
//       internalJson.fluidWagonCapacityMultiplier;
//   double get inventorySizeMultiplier => internalJson.inventorySizeMultiplier;
//   double get cargoWagonInventorySizeMultiplier =>
//       internalJson.cargoWagonInventorySizeMultiplier;
//   double get labResearchSpeedMultiplier =>
//       internalJson.labResearchSpeedMultiplier;
//   double get craftingMachineSpeedMultiplier =>
//       internalJson.craftingMachineSpeedMultiplier;
//   double get craftingMachineEnergyUsageMultiplier =>
//       internalJson.craftingMachineEnergyUsageMultiplier;
//   double get scienceCapacityMultiplier =>
//       internalJson.scienceCapacityMultiplier;
//   double get moduleConsumptionMultipler =>
//       internalJson.moduleConsumptionMultipler;
//   double get moduleSpeedMultiplier => internalJson.moduleSpeedMultiplier;
//   double get moduleProductivityMultiplier =>
//       internalJson.moduleProductivityMultiplier;
//   double get modulePollutionMultiplier =>
//       internalJson.modulePollutionMultiplier;
//   double get moduleQualityMultiplier => internalJson.moduleQualityMultiplier;
//   double get spoilTicksMultiplier => internalJson.spoilTicksMultiplier;

//   int get craftingMachineModuleSlotBonus =>
//       internalJson.craftingMachineModuleSlotBonus;
//   int get miningDrillModuleSlotsBonus =>
//       internalJson.miningDrillModuleSlotsBonus;
//   int get labModuleSlotsBonus => internalJson.labModuleSlotsBonus;

//   // Late fields
//   late final Quality? next = _getNext();
//   late final Quality? previous = _getPrevious();

//   Quality({required super.database, required this.internalJson});

//   Quality? _getNext() => _database.qualities[internalJson.next];
//   Quality? _getPrevious() => _database.qualities.values
//       .where((quality) => quality.next == this)
//       .firstOrNull;

//   QualityCompare compareToQuality(Quality other) {
//     if (this == other) {
//       return QualityCompare.equalTo;
//     } else {
//       var nextInChain = next;

//       while (nextInChain != null) {
//         if (nextInChain == other) {
//           return QualityCompare.lessThan;
//         } else {
//           nextInChain = nextInChain.next;
//         }
//       }

//       nextInChain = other.next;
//       while (nextInChain != null) {
//         if (nextInChain == this) {
//           return QualityCompare.greaterThan;
//         } else {
//           nextInChain = nextInChain.next;
//         }
//       }

//       return QualityCompare.notInChain;
//     }
//   }
// }

// enum QualityCompare { equalTo, greaterThan, lessThan, notInChain }
