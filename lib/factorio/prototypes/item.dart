part of 'prototypes.dart';

abstract class Item extends PrototypeWithIcon with Craftable {
  @override
  ItemJson get _json;

  // Delegated fields
  int get stackSize => _json.stackSize;

  List<String>? get fuelCategories => _json.fuelCategories;

  int get spoilQualityChange => _json.spoilQualityChange ?? 0;

  int get spoilTicks => _json.spoilTicks ?? 0;
  bool get qualityAffectsSpoilTicks => _json.qualityAffectsSpoilTicks ?? true;

  // Calculated fields
  final double fuelValue;

  final List<ItemProduct> rocketLaunchProducts;

  // Late fields
  Entity? get placeResult => _placeResult;

  Item? get burntResult => _burntResult;

  Item? get spoilResult => _spoilResult;
  Quality? get spoilQualityMin => _spoilQualityMin;
  Quality? get spoilQualityMax => _spoilQualityMax;

  double get weight => _weight;

  @override
  late final List<Recipe> _consumedBy;
  @override
  late final List<Recipe> _producedBy;

  late final Entity? _placeResult;

  late final Item? _burntResult;

  late final Item? _spoilResult;
  late final Quality? _spoilQualityMin;
  late final Quality? _spoilQualityMax;

  late final double _weight;

  Item._fromJsonObject(ItemJson super.json)
    : fuelValue = _convertStringToEnergy(json.fuelValue),
      rocketLaunchProducts = List.unmodifiableOf(
        (json.rocketLaunchProducts ?? const []).map(
          (productJson) => ItemProduct.fromJsonObject(productJson),
        ),
      ),
      super.fromJsonObject();

  factory Item.fromJsonObject(ItemJson json) => switch (json.type) {
    'module' => Module.fromJsonObject(json as ModuleJson),
    _ => _ItemImpl.fromJsonObject(json),
  };
}

class _ItemImpl extends Item {
  @override
  final ItemJson _json;

  _ItemImpl.fromJsonObject(super.json) : _json = json, super._fromJsonObject();
}
