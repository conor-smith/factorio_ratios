part of 'prototypes.dart';

class ItemSubgroup extends Prototype {
  @override
  final ItemSubgroupJson _json;

  // Late fields
  ItemGroup get group => _group;

  late final ItemGroup _group;

  ItemSubgroup.fromJsonObject(this._json);

  @override
  void _buildRelationships(
    Database database,
    _ComplexRelationships complexRelationships,
  ) {
    super._buildRelationships(database, complexRelationships);

    _group = database.groups[_json.group]!;
  }
}
