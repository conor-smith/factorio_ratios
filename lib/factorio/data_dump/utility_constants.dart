part of 'data_dump.dart';

class UtilityConstantsJson implements JsonObject {
  final double defaultItemWeight;
  final double defaultRocketLiftWeight;

  UtilityConstantsJson.fromJson(Map json)
    : defaultItemWeight = json['default_item_weight'].toDouble(),
      defaultRocketLiftWeight = json['default_rocket_lift_weight'].toDouble();

  @override
  Map<String, dynamic> toJson() => {
    'default_item_weight': defaultItemWeight,
    'default_rocket_lift_weight': defaultRocketLiftWeight,
  };
}
