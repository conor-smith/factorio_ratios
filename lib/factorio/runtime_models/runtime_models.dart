import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';

class RuntimeModelsCache {}

abstract class RuntimePrototype implements Comparable<RuntimePrototype> {
  Prototype get prototype;
  Quality? get quality;

  @override
  int compareTo(RuntimePrototype other) {
    if (prototype == other.prototype &&
        quality != null &&
        other.quality != null) {
      return quality!.compareTo(other.quality!);
    } else {
      return prototype.compareTo(other.prototype);
    }
  }
}

abstract class RuntimeCraftable extends RuntimePrototype {
  @override
  Craftable get prototype;
}

class RuntimeItem extends RuntimeCraftable {
  @override
  final Item prototype;
  @override
  final Quality quality;

  final double percentSpoiled;

  RuntimeItem(this.prototype, this.quality, [this.percentSpoiled = 0]);
}

class RuntimeFluid extends RuntimeCraftable {
  @override
  final Fluid prototype;
  @override
  Quality? get quality => null;

  final double temperature;

  RuntimeFluid(this.prototype, this.temperature);
}

class RuntimeModule extends RuntimePrototype {
  @override
  final Module prototype;
  @override
  final Quality quality;

  RuntimeModule(this.prototype, this.quality);
}

abstract class RuntimePoweredEntity extends RuntimePrototype {
  @override
  PoweredEntity get prototype;
  @override
  Quality get quality;

  List<RuntimeModule?> get modules;
}
