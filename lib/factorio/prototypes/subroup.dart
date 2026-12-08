part of 'prototypes.dart';

class ItemSubgroup extends Prototype {
  @override
  final ItemSubgroupJson _json;

  // Late fields
  ItemGroup get group => _group.value;

  late final SimpleRelationship<ItemGroup> _group = SimpleRelationship(
    () => _database.groups[_json.group]!,
  );

  ItemSubgroup.fromJsonObject(super.database, this._json)
    : super.fromJsonObject();

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_group]);
}
