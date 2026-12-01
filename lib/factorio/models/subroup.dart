part of 'models.dart';

class ItemSubgroup extends Prototype {
  @override
  final ItemSubgroupJson _json;

  ItemSubgroup.fromJsonObject(super.database, this._json)
    : super.fromJsonObject();

  @override
  ItemSubgroup? _determineSubgroup() => null;
}
