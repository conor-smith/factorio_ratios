part of 'prototypes.dart';

class ItemGroup extends PrototypeWithIcon {
  @override
  final ItemGroupJson _json;

  // late fields
  Set<ItemSubgroup> get subgroups => _subgroups;

  late final Set<ItemSubgroup> _subgroups;

  ItemGroup.fromJsonObject(ItemGroupJson super.json)
    : _json = json,
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.itemGroup);

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    _subgroups = Set.unmodifiable(
      database.subgroups.values.where(
        (subgroup) => subgroup._json.group == name,
      ),
    );
  }
}
