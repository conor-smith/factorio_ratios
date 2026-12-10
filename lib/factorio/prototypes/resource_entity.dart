part of 'prototypes.dart';

class ResourceEntity extends Entity {
  @override
  final ResourceEntityJson _json;

  // Delegated fields
  String get category => _json.category ?? 'basic-solid';

  // Late fields
  Set<MiningDrill> get miners => _miners.value;

  ResourceEntity.fromJsonObject(super.database, ResourceEntityJson super.json)
    : _json = json,
      super.fromJsonObject();

  late final SimpleRelationship<Set<MiningDrill>> _miners = SimpleRelationship(
    () => Set.unmodifiable(
      _database.miningDrills.values.where(
        (drill) => drill.resourceCategories.contains(category),
      ),
    ),
  );

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_miners]);
}
