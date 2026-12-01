part of 'models.dart';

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
  late final Entity? nextUpgrade;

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
}

class MinableProperties {
  final Database _database;
  final MinablePropertiesJson _json;

  // Delegated fields
  double get miningTime => _json.miningTime;

  double get fluidAmount => _json.fluidAmount ?? 0;

  // Calculated fields
  final List<Product> results;

  // Late fields
  late final Fluid? requiredFluid;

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
                  amount: _json.count!.toDouble(),
                ),
              ),
            ])
          : const [];
}

class ItemToPlace {
  final Database _database;
  final ItemToPlaceJson _json;

  // Delegated fields
  int get count => _json.count;

  // Late fields
  late final Item item;

  ItemToPlace.fromJsonObject(this._database, this._json);
}
