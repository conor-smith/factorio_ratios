part of 'prototypes.dart';

class ItemSubgroup extends Prototype {
  @override
  final ItemSubgroupJson _json;

  // Late fields
  ItemGroup get group => _group.value;

  ItemSubgroup.fromJsonObject(super.database, this._json)
    : super.fromJsonObject();

  late final SimpleRelationship<ItemGroup> _group = SimpleRelationship(
    () => _database.groups[_json.group]!,
  );

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_group]);
}
