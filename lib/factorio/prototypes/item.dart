part of 'prototypes.dart';

abstract class Item extends Craftable {
  @override
  ItemJson get _json;

  // Delegated fields
  int get stackSize => _json.stackSize;

  int get spoilQualityChange => _json.spoilQualityChange ?? 0;

  int get spoilTicks => _json.spoilTicks ?? 0;
  bool get qualityAffectsSpoilTicks => _json.qualityAffectsSpoilTicks ?? true;

  double get ingredientToWeightCoeffecient =>
      _json.ingredientToWeightCoefficient ?? 0.5;

  // Calculated fields
  final Set<String> fuelCategories;
  final double fuelValue;

  final Set<String> flags;

  final List<ItemProduct> rocketLaunchProducts;

  // Late fields
  Set<Entity> get consumedAsFuelBy => _consumedAsFuelBy.value;

  Entity? get placeResult => _placeResult.value;

  Item? get burntResult => _burntResult.value;

  Set<Item> get producedBySpoiling => _producedBySpoiling.value;
  Set<Item> get producedByBurning => _producedByBurning.value;

  Item? get spoilResult => _spoilResult.value;
  Quality? get spoilQualityMin => _spoilQualityMin.value;
  Quality? get spoilQualityMax => _spoilQualityMax.value;

  double get weight => _weight.value;

  Item._fromJsonObject(super.database, ItemJson super.json)
    : fuelCategories = json.fuelCategories != null
          ? Set.unmodifiable(json.fuelCategories!)
          : const {},
      fuelValue = _convertStringToEnergy(json.fuelValue),
      flags = json.flags != null ? Set.unmodifiable(json.flags!) : const {},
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

  late final ComplexRelationship<Set<Entity>> _consumedAsFuelBy =
      ComplexRelationship(_database._resolveFuelCategoryRelationships);

  late final SimpleRelationship<Entity?> _placeResult = SimpleRelationship(
    () => _database.entities[_json.placeResult],
  );

  late final ComplexRelationship<Set<Item>> _producedBySpoiling =
      ComplexRelationship(_database._resolveBurningAndSpoiling);
  late final ComplexRelationship<Set<Item>> _producedByBurning =
      ComplexRelationship(_database._resolveBurningAndSpoiling);

  late final SimpleRelationship<Item?> _burntResult = SimpleRelationship(
    () => _database.items[_json.burntResult],
  );

  late final SimpleRelationship<Item?> _spoilResult = SimpleRelationship(
    () => _database.items[_json.spoilResult],
  );
  late final SimpleRelationship<Quality?> _spoilQualityMin = SimpleRelationship(
    () => _database.qualities[_json.spoilQualityMin],
  );
  late final SimpleRelationship<Quality?> _spoilQualityMax = SimpleRelationship(
    () => _database.qualities[_json.spoilQualityMax],
  );

  late final ComplexRelationship<double> _weight = ComplexRelationship(
    _database._resolveItemWeights,
  );

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...rocketLaunchProducts.expand((rlp) => rlp.getRelationships()),
        _consumedAsFuelBy,
        _placeResult,
        _burntResult,
        _spoilResult,
        _producedByBurning,
        _producedBySpoiling,
        _spoilQualityMin,
        _spoilQualityMax,
        _weight,
      ]);
}

class _ItemImpl extends Item {
  @override
  final ItemJson _json;

  _ItemImpl.fromJsonObject(super.database, super.json)
    : _json = json,
      super._fromJsonObject();
}
