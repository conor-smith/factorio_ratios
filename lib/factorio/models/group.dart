// part of 'models.dart';

// class ItemGroup extends PrototypeWithIcon {
//   @override
//   final ItemGroupJson internalJson;

//   late final List<ItemSubgroup> subgroups = _getSubgroups();

//   ItemGroup({required super.database, required this.internalJson});

//   @override
//   ItemSubgroup? _getSubgroup() => null;

//   List<ItemSubgroup> _getSubgroups() => List.unmodifiableOf(
//     _database.subgroups.values
//         .where((subgroup) => subgroup.group == this)
//         .toList(growable: false)
//       ..sort(),
//   );
// }
