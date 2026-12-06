part of 'prototypes.dart';

class ResourceEntity extends Entity {
  @override
  final ResourceEntityJson _json;

  // Delegated fields
  String get category => _json.category ?? 'basic-solid';

  // Late fields
  Set<MiningDrill> get miners => _miners;

  late final Set<MiningDrill> _miners;

  ResourceEntity.fromJsonObject(ResourceEntityJson super.json)
    : _json = json,
      super.fromJsonObject();

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    _miners =
        complexRelationships.resourceCategoriesToDrills[category] ?? const {};
  }
}
