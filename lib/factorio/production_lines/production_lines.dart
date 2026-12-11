import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/factorio/runtime_models/runtime_models.dart';

abstract class ProductionLine {
  String get name;
  Icon get icon;

  List<ProductionLineInput> get inputs;
  List<ProductionLineOutput> get outputs;
}

abstract class ProductionLineInput {
  InputType get type;
  Craftable get input;

  bool accepts(RuntimeCraftable asInput);
}

class ItemInput implements ProductionLineInput {
  @override
  final InputType type;
  @override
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

class FluidInput implements ProductionLineInput {
  @override
  final InputType type;
  @override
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

abstract class ProductionLineOutput {
  OutputType get type;
  Craftable get output;
}

class ItemOutput implements ProductionLineOutput {
  @override
  final OutputType type;
  @override
  final Item output;
  final Quality quality;
  final double? spoilPercentage;

  bool get independentSpoilPercentage => spoilPercentage != null;

  ItemOutput(this.type, this.output, this.quality, this.spoilPercentage);
}

class FluidOutput implements ProductionLineOutput {
  @override
  final OutputType type;
  @override
  final Fluid output;
  final double temperature;

  FluidOutput(this.type, this.output, this.temperature);
}

enum InputType { ingredient, fuel, drillFluid }

enum OutputType { product, spoilage, burnt, spentFluid }
