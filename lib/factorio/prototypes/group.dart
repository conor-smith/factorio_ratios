part of 'prototypes.dart';

class ItemGroup extends PrototypeWithIcon {
  @override
  final ItemGroupJson _json;

  ItemGroup.fromJsonObject(ItemGroupJson super.json)
    : _json = json,
      super.fromJsonObject(expectedIconSize: ExpectedIconSize.itemGroup);
}
