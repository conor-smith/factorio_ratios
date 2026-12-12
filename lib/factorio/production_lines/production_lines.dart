import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/factorio/runtime_models/runtime_models.dart';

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

  final Map<RuntimePoweredEntity, double> machines;

  final double electricalPowerConsumption;

  ProductionLineIo({
    Map<RuntimeCraftable, double>? requiredInputs,
    Map<RuntimeCraftable, double>? requiredOutupts,
    Map<RuntimeCraftable, double>? inputs,
    Map<RuntimeCraftable, double>? outputs,
    Map<RuntimePoweredEntity, double>? machines,
    this.electricalPowerConsumption = 0,
  }) : requiredInputs = requiredInputs != null
           ? Map.unmodifiableOf(requiredInputs)
           : const {},
       requiredOutputs = requiredOutupts != null
           ? Map.unmodifiableOf(requiredOutupts)
           : const {},
       inputs = inputs != null ? Map.unmodifiableOf(inputs) : const {},
       outputs = outputs != null ? Map.unmodifiableOf(outputs) : const {},
       machines = machines != null ? Map.unmodifiableOf(machines) : const {};
}

enum InputType { ingredient, fuel, drillFluid }

enum OutputType { product, spoilage, burnt, spentFluid }
