part of 'prototypes.dart';

abstract class Item extends PrototypeWithIcon implements Craftable {
  @override
  ItemJson get _json;

  // Delegated fields
  int get stackSize => _json.stackSize;

  int get spoilQualityChange => _json.spoilQualityChange ?? 0;

  int get spoilTicks => _json.spoilTicks ?? 0;
  bool get qualityAffectsSpoilTicks => _json.qualityAffectsSpoilTicks ?? true;

  // Calculated fields
  final Set<String> fuelCategories;
  final double fuelValue;

  final List<ItemProduct> rocketLaunchProducts;

  // Late fields
  @override
  Set<Recipe> get consumedBy => _consumedBy;
  @override
  Set<Recipe> get producedBy => _producedBy;

  Set<Entity> get consumedAsFuelBy => _consumedAsFuelBy;

  Entity? get placeResult => _placeResult;

  Item? get burntResult => _burntResult;

  Set<Item> get producedBySpoiling => _producedBySpoiling;
  Set<Item> get producedByBurning => _producedByBurning;

  Item? get spoilResult => _spoilResult;
  Quality? get spoilQualityMin => _spoilQualityMin;
  Quality? get spoilQualityMax => _spoilQualityMax;

  double get weight => _weight;

  late final Set<Recipe> _consumedBy;
  late final Set<Recipe> _producedBy;

  late final Set<Entity> _consumedAsFuelBy;

  late final Entity? _placeResult;

  late final Set<Item> _producedBySpoiling;
  late final Set<Item> _producedByBurning;

  late final Item? _burntResult;

  late final Item? _spoilResult;
  late final Quality? _spoilQualityMin;
  late final Quality? _spoilQualityMax;

  late final double _weight;

  Item._fromJsonObject(ItemJson super.json)
    : fuelCategories = json.fuelCategories != null
          ? Set.unmodifiable(json.fuelCategories!)
          : const {},
      fuelValue = _convertStringToEnergy(json.fuelValue),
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

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    for (var rlp in rocketLaunchProducts) {
      rlp._buildRelationships(database);
    }

    _consumedBy = complexRelationships.itemsToConsumedBy[this] ?? const {};
    _producedBy = complexRelationships.itemsToProducedBy[this] ?? const {};

    _consumedAsFuelBy = Set.unmodifiable(
      fuelCategories.expand(
        (category) =>
            complexRelationships.fuelCategoriesToEntities[category] ?? const {},
      ),
    );

    _placeResult = database.entities[_json.placeResult];

    _burntResult = database.items[_json.burntResult];

    _producedBySpoiling =
        complexRelationships.producedBySpoiling[this] ?? const {};
    _producedByBurning =
        complexRelationships.producedByBurning[this] ?? const {};

    _spoilResult = database.items[_json.spoilResult];
    _spoilQualityMin = database.qualities[_json.spoilQualityMin];
    _spoilQualityMax = database.qualities[_json.spoilQualityMax];
  }
}

class _ItemImpl extends Item {
  @override
  final ItemJson _json;

  _ItemImpl.fromJsonObject(super.json) : _json = json, super._fromJsonObject();
}
