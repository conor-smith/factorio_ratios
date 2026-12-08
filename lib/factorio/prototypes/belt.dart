part of 'prototypes.dart';

class Belt extends Entity {
  @override
  final BeltJson _json;

  // Delegated fields
  double get speed => _json.speed;

  Belt.fromJsonObject(super.database, BeltJson super.json)
    : _json = json,
      super.fromJsonObject();
}
