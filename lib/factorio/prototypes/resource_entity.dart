part of 'prototypes.dart';

class ResourceEntity extends Entity {
  @override
  final ResourceEntityJson _json;

  // Delegated fields
  String get category => _json.category ?? 'basic-solid';

  ResourceEntity.fromObjectJson(ResourceEntityJson super.json)
    : _json = json,
      super.fromJsonObject();
}
