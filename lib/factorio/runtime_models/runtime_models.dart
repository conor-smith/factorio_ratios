import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/utility/collections.dart';

class RuntimeModelsCache {}

abstract class RuntimePrototype implements Comparable<RuntimePrototype> {
  PrototypeWithIcon get prototype;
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

  @override
  final int hashCode;

  RuntimeItem._(this.prototype, this.quality, this.percentSpoiled)
    : hashCode =
          prototype.hashCode + quality.hashCode + percentSpoiled.hashCode;

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is RuntimeItem &&
          prototype == other.prototype &&
          quality == other.quality &&
          percentSpoiled == other.percentSpoiled;
}

class RuntimeFluid extends RuntimeCraftable {
  @override
  final Fluid prototype;
  @override
  Quality? get quality => null;

  final double temperature;

  @override
  final int hashCode;

  RuntimeFluid._(this.prototype, this.temperature)
    : hashCode = prototype.hashCode + temperature.hashCode;

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is RuntimeFluid &&
          prototype == other.prototype &&
          temperature == other.temperature;
}

class RuntimeModule extends RuntimePrototype {
  @override
  final Module prototype;
  @override
  final Quality quality;

  @override
  final int hashCode;

  RuntimeModule(this.prototype, this.quality)
    : hashCode = prototype.hashCode + quality.hashCode + 100;

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is RuntimeModule &&
          prototype == other.prototype &&
          quality == other.quality;
}

abstract class RuntimePoweredEntity extends RuntimePrototype {
  @override
  PoweredEntity get prototype;
  @override
  Quality get quality;

  Map<RuntimeModule, int> get modules;
}

class RuntimeBeacon extends RuntimePoweredEntity {
  @override
  final Beacon prototype;
  @override
  final Quality quality;

  @override
  final Map<RuntimeModule, int> modules;

  @override
  final int hashCode;

  RuntimeBeacon(this.prototype, this.quality, Map<RuntimeModule, int> modules)
    : modules = Map.unmodifiableOf(modules),
      hashCode =
          prototype.hashCode + quality.hashCode + createHashFromMap(modules);

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is RuntimeBeacon &&
          prototype == other.prototype &&
          quality == other.quality &&
          compareMaps(modules, other.modules);
}

abstract class RuntimeProductionLineMachine extends RuntimePoweredEntity {
  Map<RuntimeBeacon, double> get beacons;
}
