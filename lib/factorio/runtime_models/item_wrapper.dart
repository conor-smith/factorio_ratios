part of 'runtime_models.dart';

abstract class ItemWrapper extends PrototypeWithQuality {
  @override
  Item get prototype;

  final int qSpoilTicks;

  ItemWrapper(super.quality, Item prototype)
    : qSpoilTicks = prototype.qualityAffectsSpoilTicks
          ? (prototype.spoilTicks * quality.spoilTicksMultiplier).ceil()
          : prototype.spoilTicks;
}
