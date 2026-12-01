part of 'models.dart';

abstract class Item extends UsableInRecipes {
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
  late final Entity? placeResult;

  late final Item? burntResult;

  late final Item? spoilResult;
  late final Quality? spoilQualityMin;
  late final Quality? spoilQualityMax;

  late final double weight;

  Item._fromJsonObject(super.database, ItemJson super.json)
    : fuelValue = _convertStringToEnergy(json.fuelValue),
      rocketLaunchProducts = List.unmodifiableOf(
        (json.rocketLaunchProducts ?? const []).map(
          (productJson) => ItemProduct.fromJsonObject(database, productJson),
        ),
      ),
      super.fromJsonObject();

  factory Item.fromJsonObject(Database database, ItemJson json) =>
      switch (json.type) {
        'module' => Module.fromJsonObject(database, json as ModuleJson),
        _ => _ItemImpl.fromJsonObject(database, json),
      };
}

class _ItemImpl extends Item {
  @override
  final ItemJson _json;

  _ItemImpl.fromJsonObject(super.database, super.json)
    : _json = json,
      super._fromJsonObject();
}
