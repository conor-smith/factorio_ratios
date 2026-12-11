part of 'prototypes.dart';

class Quality extends PrototypeWithIcon {
  @override
  final QualityJson _json;

  // Delegated fields
  bool get drawSpriteByDefault => _json.drawSpriteByDefault ?? true;

  int get level => _json.level;

  double get nextProbability => _json.nextProbability ?? 0;
  double get chainProbability =>
      _json.chainProbability ?? (nextProbability * 0.1).clamp(0, 1);
  double get previousProbability => _json.previousProbability ?? 0;
  double get previousChainProbability =>
      _json.previousChainProbability ?? (previousProbability * 0.1).clamp(0, 1);

  double get beaconPowerUsageMultiplier =>
      _json.beaconPowerUsageMultiplier ?? 1;
  double get sciencePackDrainMultiplier =>
      _json.sciencePackDrainMultiplier ?? 1;

  double get defaultMultiplier => _json.defaultMultiplier ?? 1 + (0.3 * level);
  double get inserterSpeedMultiplier =>
      _json.inserterSpeedMultiplier ?? defaultMultiplier;
  double get fluidWagonCapacityMultiplier =>
      _json.fluidWagonCapacityMultiplier ?? defaultMultiplier;
  double get cargoWagonInventorySizeMultiplier =>
      _json.cargoWagonInventorySizeMultiplier ?? defaultMultiplier;
  double get labResearchSpeedMultiplier =>
      _json.labResearchSpeedMultiplier ?? defaultMultiplier;
  double get craftingMachineSpeedMultiplier =>
      _json.craftingMachineSpeedMultiplier ?? defaultMultiplier;
  double get craftingMachineEnergyUsageMutliplier =>
      _json.craftingMachineEnergyUsageMutliplier ?? 1;
  double get toolDurabilityMultiplier =>
      _json.toolDurabilityMultiplier ?? 1.0 + level;
  double get scienceCapacityMultiplier =>
      _json.scienceCapacityMultiplier ?? toolDurabilityMultiplier;

  double get moduleConsumptionMultiplier =>
      _json.moduleConsumptionMultiplier ?? defaultMultiplier;
  double get moduleSpeedMultiplier =>
      _json.moduleSpeedMultiplier ?? defaultMultiplier;
  double get moduleProductivityMultiplier =>
      _json.moduleProductivityMultiplier ?? defaultMultiplier;
  double get modulePollutionMultiplier =>
      _json.modulePollutionMultiplier ?? defaultMultiplier;
  double get moduleQualityMultiplier =>
      _json.moduleQualityMultiplier ?? defaultMultiplier;

  double get spoilTicksMultiplier =>
      _json.spoilTicksMultiplier ?? defaultMultiplier;

  int get beaconModuleSlotsBonus => _json.beaconModuleSlotsBonus ?? level;
  int get craftingMachineModuleSlotsBonus =>
      _json.craftingMachineModuleSlotsBonus ?? level;
  int get miningDrillModuleSlotsBonus =>
      _json.miningDrillModuleSlotsBonus ?? level;
  int get labModuleSlotsBonus => _json.labModuleSlotsBonus ?? level;

  // Late fields
  Quality? get next => _next.value;
  Quality? get previous => _previous.value;

  List<Quality> get qualityChain => _qualityChain.value;

  Quality.fromJsonObject(super.database, QualityJson super.json)
    : _json = json,
      super.fromJsonObject();

  late final SimpleRelationship<Quality?> _next = SimpleRelationship(
    () => _database.qualities[_json.next],
  );
  late final ComplexRelationship<Quality?> _previous = ComplexRelationship(
    () => _database._resolveQualityChains(),
  );

  late final ComplexRelationship<List<Quality>> _qualityChain =
      ComplexRelationship(() => _database._resolveQualityChains());

  // Returns lower if other is lower than this, higher if etc
  QualityChainComparison compareToInChain(Quality other) {
    if (this == other) {
      return QualityChainComparison.equal;
    }

    var indexOfThis = qualityChain.indexOf(this);
    var indexOfOther = qualityChain.indexOf(other);

    if (indexOfOther == -1) {
      return QualityChainComparison.notInChain;
    } else if (indexOfOther > indexOfThis) {
      return QualityChainComparison.higher;
    } else {
      return QualityChainComparison.lower;
    }
  }

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_next, _previous, _qualityChain]);
}

enum QualityChainComparison { lower, higher, equal, notInChain }
