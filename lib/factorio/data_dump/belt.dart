part of 'data_dump.dart';

class BeltJson extends EntityJson {
  final double speed;

  BeltJson.fromJson(super.json)
    : speed = json['speed'].toDouble(),
      super.fromJson();
}
