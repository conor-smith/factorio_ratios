part of 'models.dart';

class ResourceEntity extends Entity {
  @override
  final ResourceEntityJson _json;

  // Delegated fields
  String get category => _json.category ?? 'basic-solid';

  ResourceEntity.fromObjectJson(super.database, ResourceEntityJson super.json)
    : _json = json,
      super.fromJsonObject();
}
