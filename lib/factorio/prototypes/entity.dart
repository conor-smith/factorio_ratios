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
  Entity? get nextUpgrade => _nextUpgrade;

  late final Entity? _nextUpgrade;

  Entity.fromJsonObject(EntityJson super.json)
    : minable = json.minable != null
          ? MinableProperties.fromJsonObject(json.minable!)
          : null,
      heatingEnergy = _convertStringToEnergy(json.heatingEnergy),
      placeableBy = List.unmodifiableOf(
        (json.placeableBy ?? const []).map(
          (pbJson) => ItemToPlace.fromJsonObject(pbJson),
        ),
      ),
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    minable?._buildRelationships(database);

    for (var toPlace in placeableBy) {
      toPlace._buildRelationships(database);
    }

    _nextUpgrade = database.entities[_json.nextUpgrade];
  }
}

abstract class PoweredEntity implements Entity {
  EnergySource get energySource;
}

class MinableProperties {
  final MinablePropertiesJson _json;

  // Delegated fields
  double get miningTime => _json.miningTime;

  double get fluidAmount => _json.fluidAmount ?? 0;

  // Calculated fields
  final List<Product> results;

  // Late fields
  Fluid? get requiredFluid => _requiredFluid;

  late final Fluid? _requiredFluid;

  MinableProperties.fromJsonObject(this._json)
    : results = _json.results != null
          ? List.unmodifiableOf(
              _json.results!.map((pJson) => Product.fromJsonObject(pJson)),
            )
          : _json.result != null
          ? List.unmodifiableOf([
              ItemProduct.fromJsonObject(
                ItemProductJson(
                  name: _json.result!,
                  amount: _json.count?.toDouble() ?? 1,
                ),
              ),
            ])
          : const [];

  void _buildRelationships(Database database) {
    _requiredFluid = database.fluids[_json.requiredFluid];

    for (var result in results) {
      result._buildRelationships(database);
    }
  }
}

class ItemToPlace {
  final ItemToPlaceJson _json;

  // Delegated fields
  int get count => _json.count;

  // Late fields
  Item get item => _item;

  late final Item _item;

  ItemToPlace.fromJsonObject(this._json);

  void _buildRelationships(Database database) =>
      _item = database.items[_json.item]!;
}
