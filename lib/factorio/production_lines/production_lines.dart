import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/factorio/runtime_models/runtime_models.dart';
import 'package:factorio_ratios/utility/collections.dart';

abstract class ProductionLine {
  String get name;
  Icon get icon;

  List<ProductionLineInputSpec> get inputs;
  List<ProductionLineOutputSpec> get outputs;

  IoSpecRatios? get ioSpecRatios;

  ProductionLineIo calculateIo({
    Map<RuntimeCraftable, double> requiredInputs,
    Map<RuntimeCraftable, double> requiredOutputs,
  });
}

enum InputType { ingredient, fuel, drillFluid }

enum OutputType { product, spoilage, burnt, spentFluid }

abstract class ProductionLineInputSpec {
  InputType get type;

  bool accepts(RuntimeCraftable asInput);
}

class ItemInput implements ProductionLineInputSpec {
  @override
  final InputType type;
  final Item input;
  final Quality? minQuality;
  final Quality? maxQuality;

  ItemInput(this.type, this.input, {this.minQuality, this.maxQuality});

  @override
  bool accepts(RuntimeCraftable asInput) =>
      asInput is RuntimeItem &&
      input == asInput.prototype &&
      const {
        QualityChainComparison.higher,
        QualityChainComparison.equal,
        null,
      }.contains(minQuality?.compareToInChain(asInput.quality)) &&
      const {
        QualityChainComparison.lower,
        QualityChainComparison.equal,
        null,
      }.contains(maxQuality?.compareToInChain(asInput.quality));
}

class FluidInput implements ProductionLineInputSpec {
  @override
  final InputType type;
  final Fluid input;
  final double minTemperature;
  final double maxTemperature;

  FluidInput(
    this.type,
    this.input, {
    double? minTemperature,
    double? maxTemperature,
  }) : minTemperature = minTemperature ?? input.defaultTemperature,
       maxTemperature = maxTemperature ?? input.maxTemperature;

  @override
  bool accepts(RuntimeCraftable asInput) =>
      asInput is RuntimeFluid &&
      asInput.temperature <= maxTemperature &&
      asInput.temperature >= minTemperature;
}

class ItemFuelInput implements ProductionLineInputSpec {
  @override
  InputType get type => InputType.fuel;

  final Set<Item> acceptedFuels;

  ItemFuelInput(Iterable<Item> acceptedFuels)
    : acceptedFuels = Set.unmodifiable(acceptedFuels);

  @override
  bool accepts(RuntimeCraftable asInput) =>
      asInput is RuntimeItem && acceptedFuels.contains(asInput.prototype);
}

class FluidFuelInput implements ProductionLineInputSpec {
  @override
  InputType get type => InputType.fuel;

  final Fluid? filter;
  final double minTemperature;
  final double maxTemperature;

  FluidFuelInput({this.filter, double? minTemperature, double? maxTemperature})
    : minTemperature = minTemperature ?? double.negativeInfinity,
      maxTemperature = maxTemperature ?? double.infinity;

  @override
  bool accepts(RuntimeCraftable asInput) =>
      asInput is RuntimeFluid &&
      (filter == null || asInput.prototype == filter) &&
      asInput.temperature >= minTemperature &&
      asInput.temperature <= maxTemperature;
}

abstract class ProductionLineOutputSpec {
  OutputType get type;
  Craftable get output;
}

class ItemOutput implements ProductionLineOutputSpec {
  @override
  final OutputType type;
  @override
  final Item output;
  final Quality quality;
  final bool alwaysFresh;

  ItemOutput(this.type, this.output, this.quality, [this.alwaysFresh = true]);
}

class FluidOutput implements ProductionLineOutputSpec {
  @override
  final OutputType type;
  @override
  final Fluid output;
  final double temperature;

  FluidOutput(this.type, this.output, this.temperature);
}

class IoSpecRatios {
  final Map<ProductionLineInputSpec, double> inputs;
  final Map<ProductionLineOutputSpec, double> outputs;

  IoSpecRatios(
    Map<ProductionLineInputSpec, double> inputs,
    Map<ProductionLineOutputSpec, double> outputs,
  ) : inputs = Map.unmodifiableOf(inputs),
      outputs = Map.unmodifiableOf(outputs);

  factory IoSpecRatios.convertToRatios(
    Map<ProductionLineInputSpec, double> inputs,
    Map<ProductionLineOutputSpec, double> outputs,
  ) {
    var largestNumber = inputs.values
        .followedBy(outputs.values)
        .fold(0.0, (largest, value) => value > largest ? value : largest);

    if (largestNumber == 0) {
      return IoSpecRatios(inputs, outputs);
    } else {
      return IoSpecRatios(
        inputs.map((key, value) => MapEntry(key, value / largestNumber)),
        outputs.map((key, value) => MapEntry(key, value / largestNumber)),
      );
    }
  }
}

class ProductionLineIo {
  final Map<RuntimeCraftable, double> requiredInputs;
  final Map<RuntimeCraftable, double> requiredOutputs;

  final Map<RuntimeCraftable, double> inputs;
  final Map<RuntimeCraftable, double> outputs;

  final double scienceProduction;

  Map<Pair<Surface?, RuntimePoweredEntity?>, RuntimePoweredEntityData>
  entityData;

  ProductionLineIo({
    Map<RuntimeCraftable, double>? requiredInputs,
    Map<RuntimeCraftable, double>? requiredOutputs,
    Map<RuntimeCraftable, double>? inputs,
    Map<RuntimeCraftable, double>? outputs,
    this.scienceProduction = 0,
    Map<Pair<Surface, RuntimePoweredEntity>, RuntimePoweredEntityData>?
    entityData,
  }) : requiredInputs = unmodifiableMapOrConst(requiredInputs),
       requiredOutputs = unmodifiableMapOrConst(requiredOutputs),
       inputs = unmodifiableMapOrConst(inputs),
       outputs = unmodifiableMapOrConst(outputs),
       entityData = unmodifiableMapOrConst(entityData);
}

class RuntimePoweredEntityData {
  final double amount;
  final double electricPowerConsumption;
  final double heatingEnergyConsumption;
  final Map<String, double> pollution;
  final Map<RuntimeCraftable, double> fuelConsumption;

  RuntimePoweredEntityData({
    required this.amount,
    this.electricPowerConsumption = 0,
    this.heatingEnergyConsumption = 0,
    Map<String, double>? pollution,
    Map<RuntimeCraftable, double>? fuelConsumption,
  }) : pollution = unmodifiableMapOrConst(pollution),
       fuelConsumption = unmodifiableMapOrConst(fuelConsumption);

  factory RuntimePoweredEntityData.combine(
    Iterable<RuntimePoweredEntityData> toCombine,
  ) {
    double amount = 0;
    double electricPowerConsumption = 0;
    double heatingEnergyConsumption = 0;
    Map<String, double> pollution = {};
    Map<RuntimeCraftable, double> fuelConsumption = {};

    for (var data in toCombine) {
      amount += data.amount;
      electricPowerConsumption += data.electricPowerConsumption;
      heatingEnergyConsumption += data.heatingEnergyConsumption;
      pollution.addMap(data.pollution);
      fuelConsumption.addMap(data.fuelConsumption);
    }

    pollution.removeZeros();
    fuelConsumption.removeZeros();

    return RuntimePoweredEntityData(
      amount: amount,
      electricPowerConsumption: electricPowerConsumption,
      heatingEnergyConsumption: heatingEnergyConsumption,
      pollution: pollution,
      fuelConsumption: fuelConsumption,
    );
  }
}

// TODO - Move to utility
extension NumberMap<K, V extends num> on Map<K, V> {
  void addMap(Map<K, V> toAdd) => toAdd.forEach(
    (key, value) => update(
      key,
      (accumulator) => accumulator + value as V,
      ifAbsent: () => value,
    ),
  );

  void removeZeros() => removeWhere((_, value) => value == 0);
}

// TODO - Move to utility
class Pair<K, V> {
  final K f1;
  final V f2;

  @override
  final int hashCode;

  Pair(this.f1, this.f2) : hashCode = f1.hashCode + f2.hashCode * 2;

  @override
  bool operator ==(Object other) =>
      super == other || other is Pair<K, V> && f1 == other.f1 && f2 == other.f2;
}
