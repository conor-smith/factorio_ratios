import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';
import 'package:factorio_ratios/utility/collections.dart';

abstract class RuntimePrototype implements Comparable<RuntimePrototype> {
  PrototypeWithIcon get prototype;
  Quality? get quality;

  late final Icon adjustedIcon = quality != null
      ? prototype.icon.withQuality(quality!)
      : prototype.icon;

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

  final int adjustedSpoilTicks;

  @override
  final int hashCode;

  RuntimeItem._(this.prototype, this.quality, this.percentSpoiled)
    : adjustedSpoilTicks = (prototype.spoilTicks * quality.spoilTicksMultiplier)
          .floor(),
      hashCode =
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

  final Effect adjustedEffect;

  @override
  final int hashCode;

  RuntimeModule._(this.prototype, this.quality)
    : adjustedEffect = Effect(
        consumption:
            prototype.effect.consumption * quality.moduleConsumptionMultiplier,
        speed: prototype.effect.speed * quality.moduleSpeedMultiplier,
        productivity:
            prototype.effect.productivity *
            quality.moduleProductivityMultiplier,
        pollution:
            prototype.effect.pollution * quality.modulePollutionMultiplier,
        quality: prototype.effect.quality * quality.moduleQualityMultiplier,
      ),
      hashCode = prototype.hashCode + quality.hashCode + 100;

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

  RuntimeBeacon._(this.prototype, this.quality, Map<RuntimeModule, int> modules)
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
  Map<RuntimeBeacon, int> get beacons;
}

class RuntimeCraftingMachine extends RuntimeProductionLineMachine {
  @override
  final CraftingMachine prototype;
  @override
  final Quality quality;

  @override
  final Map<RuntimeModule, int> modules;
  @override
  final Map<RuntimeBeacon, int> beacons;

  late final Effect adjustedEffect;

  late final double adjustedCraftingSpeed;
  late final double adjustedPowerConsumption;
  late final Map<String, double> adjustedPollution;

  late final Map<EffectData, double> consumptionEffectData;
  late final Map<EffectData, double> speedEffectData;
  late final Map<EffectData, double> productivityEffectData;
  late final Map<EffectData, double> pollutionEffectData;
  late final Map<EffectData, double> qualityEffectData;

  @override
  final int hashCode;

  RuntimeCraftingMachine._({
    required this.prototype,
    required this.quality,
    required Map<RuntimeModule, int> modules,
    required Map<RuntimeBeacon, int> beacons,
  }) : modules = unmodifiableMapOrConst(modules),
       beacons = unmodifiableMapOrConst(beacons),
       hashCode =
           prototype.hashCode +
           quality.hashCode +
           createHashFromMap(modules) +
           createHashFromMap(beacons) {
    // TODO - Error checking?
  }

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is RuntimeCraftingMachine &&
          prototype == other.prototype &&
          quality == other.quality &&
          compareMaps(modules, other.modules) &&
          compareMaps(beacons, other.beacons);
}

class EffectData {
  final EffectDataType type;
  final RuntimePrototype cause;

  @override
  final int hashCode;

  EffectData(this.type, this.cause) : hashCode = type.hashCode + cause.hashCode;

  @override
  bool operator ==(Object other) =>
      super == other ||
      other is EffectData && type == other.type && cause == other.cause;
}

enum EffectDataType {
  max,
  min,
  module,
  beacon,
  baseEffect,
  effectNotAllowed,
  moduleEffectsNotAllowed,
  beaconEffectsNotAllowed,
  surfaceEffectsNotAllowed,
}
