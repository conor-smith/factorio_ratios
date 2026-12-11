import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/factorio/runtime_models/runtime_models.dart';

abstract class ProductionLine {
  String get name;
  Icon get icon;

  List<RequiredInput> get requiredInputs;
  List<RuntimeCraftable> get outputs;
}

abstract class RequiredInput {
  Craftable get input;

  bool accepts(RuntimeCraftable asInput);
}

class ItemInput implements RequiredInput {
  @override
  final Item input;
  final Quality? minQuality;
  final Quality? maxQuality;

  ItemInput(this.input, {this.minQuality, this.maxQuality});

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

class FluidInput implements RequiredInput {
  @override
  final Fluid input;
  final double minTemperature;
  final double maxTemperature;

  FluidInput(this.input, {double? minTemperature, double? maxTemperature})
    : minTemperature = minTemperature ?? input.defaultTemperature,
      maxTemperature = maxTemperature ?? input.maxTemperature;

  @override
  bool accepts(RuntimeCraftable asInput) =>
      asInput is RuntimeFluid &&
      asInput.temperature <= maxTemperature &&
      asInput.temperature >= minTemperature;
}
