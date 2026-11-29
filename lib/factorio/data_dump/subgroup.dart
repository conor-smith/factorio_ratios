part of 'data_dump.dart';

class ItemSubgroup extends Prototype {
  // Hidden json fields
  final String _jsonGroup;

  // Late fields
  late final ItemGroup group = _getGroup();

  late final List<SolidItem> solidItems = _getSortedPrototypesInSubgroup(
    _database.solidItems.values,
  );
  late final List<Fluid> fluids = _getSortedPrototypesInSubgroup(
    _database.fluids.values,
  );
  late final List<CraftingMachine> craftingMachines =
      _getSortedPrototypesInSubgroup(_database.craftingMachines.values);
  late final List<Recipe> recipes = _getSortedPrototypesInSubgroup(
    _database.recipes.values,
  );
  late final List<Item> items = _getItemsInSubgroup();

  ItemSubgroup._({
    required super.database,
    required super.name,
    required super.type,
    required super.order,
    required this._jsonGroup,
  }) : super._(localisedName: null, jsonSubgroup: null);

  ItemSubgroup.fromJson(Database database, Map json)
    : this._(
        database: database,
        name: json['name'],
        type: json['type'],
        order: json['order'],
        jsonGroup: json['group'],
      );

  @override
  ItemSubgroup? _getSubgroup() => null;

  ItemGroup _getGroup() => _database.groups[_jsonGroup]!;

  List<T> _getSortedPrototypesInSubgroup<T extends Prototype>(
    Iterable<T> items,
  ) => List.unmodifiableOf(
    items.where((item) => item.subgroup == this).toList(growable: false)
      ..sort(),
  );
  List<Item> _getItemsInSubgroup() =>
      List.unmodifiableOf([...solidItems, ...fluids]..sort());
}
