part of 'prototypes.dart';

class ItemGroup extends PrototypeWithIcon {
  @override
  final ItemGroupJson _json;

  // late fields
  Set<ItemSubgroup> get subgroups => _subgroups.value;

  late final SimpleRelationship<Set<ItemSubgroup>> _subgroups =
      SimpleRelationship(
        () => Set.unmodifiable(
          _database.subgroups.values.where(
            (subgroup) => subgroup.group == this,
          ),
        ),
      );

  ItemGroup.fromJsonObject(super.database, ItemGroupJson super.json)
    : _json = json,
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.itemGroup);

  @override
  Iterable<Relationship> getRelationships() =>
      super.getRelationships().followedBy([_subgroups]);
}
