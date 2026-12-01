part of 'models.dart';

class ItemGroup extends PrototypeWithIcon {
  @override
  final ItemGroupJson _json;

  ItemGroup.fromJsonObject(super.database, ItemGroupJson super.json)
    : _json = json,
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.itemGroup);

  @override
  ItemSubgroup? _determineSubgroup() => null;
}
