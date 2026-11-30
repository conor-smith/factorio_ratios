part of 'data_dump.dart';

class ItemGroup extends PrototypeWithIcon {
  // Late fields
  late final List<ItemSubgroup> subgroups = _getSubgroups();

  ItemGroup.fromJson(super.database, super.json)
    : super.fromJson(expectedSize: ExpectedIconSize.itemGroup);

  @override
  ItemSubgroup? _getSubgroup() => null;

  List<ItemSubgroup> _getSubgroups() => List.unmodifiableOf(
    _database.subgroups.values.where((subgroup) => subgroup.group == this),
  );
}
