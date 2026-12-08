part of 'prototypes.dart';

abstract class Entity extends PrototypeWithIcon {
  @override
  EntityJson get _json;

  // Delegated fields
  Map<String, double>? get emissionsPerSecond =>
      _json.emissionsPerSecond ?? const {};

  // Calculated fields
  final MinableProperties? minable;
  final double heatingEnergy;
  final List<ItemToPlace> placeableBy;

  // Late fields
  Entity? get nextUpgrade => _nextUpgrade.value;

  late final SimpleRelationship<Entity?> _nextUpgrade = SimpleRelationship(
    () => _database.entities[_json.nextUpgrade],
  );

  Entity.fromJsonObject(super.database, EntityJson super.json)
    : minable = json.minable != null
          ? MinableProperties.fromJsonObject(database, json.minable!)
          : null,
      heatingEnergy = _convertStringToEnergy(json.heatingEnergy),
      placeableBy = List.unmodifiableOf(
        (json.placeableBy ?? const []).map(
          (pbJson) => ItemToPlace.fromJsonObject(database, pbJson),
        ),
      ),
      super.fromJsonObject();

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([
        ...minable?.getRelationships() ?? const [],
        ...placeableBy.expand((toPlace) => toPlace.getRelationships()),
        _nextUpgrade,
      ]);
}

abstract class PoweredEntity implements Entity {
  EnergySource get energySource;
  double get energyUsage;
}

class MinableProperties implements HasRelationships {
  final Database _database;
  final MinablePropertiesJson _json;

  // Delegated fields
  double get miningTime => _json.miningTime;

  double get fluidAmount => _json.fluidAmount ?? 0;

  // Calculated fields
  final List<Product> results;

  // Late fields
  Fluid? get requiredFluid => _requiredFluid.value;

  late final SimpleRelationship<Fluid?> _requiredFluid = SimpleRelationship(
    () => _database.fluids[_json.requiredFluid],
  );

  MinableProperties.fromJsonObject(this._database, this._json)
    : results = _json.results != null
          ? List.unmodifiableOf(
              _json.results!.map(
                (pJson) => Product.fromJsonObject(_database, pJson),
              ),
            )
          : _json.result != null
          ? List.unmodifiableOf([
              ItemProduct.fromJsonObject(
                _database,
                ItemProductJson(
                  name: _json.result!,
                  amount: _json.count?.toDouble() ?? 1,
                ),
              ),
            ])
          : const [];

  @override
  Iterable<Relationship> getRelationships() => [
    ...results.expand((product) => product.getRelationships()),
    _requiredFluid,
  ];
}

class ItemToPlace implements HasRelationships {
  final Database _database;
  final ItemToPlaceJson _json;

  // Delegated fields
  int get count => _json.count;

  // Late fields
  Item get item => _item.value;

  late final SimpleRelationship<Item> _item = SimpleRelationship(
    () => _database.items[_json.item]!,
  );

  ItemToPlace.fromJsonObject(this._database, this._json);

  @override
  Iterable<Relationship> getRelationships() => [_item];
}
