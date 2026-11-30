part of 'data_dump.dart';

class IconDataJson {
  final String icon;
  final int? iconSize;
  final ColourJson? tint;
  final VectorJson? shift;
  final double? scale;
  final bool? floating;

  IconDataJson.fromJson(Map json)
    : icon = json['icon'],
      iconSize = json['icon_size'],
      tint = ColourJson.fromJson(json['tint']),
      shift = VectorJson.fromJson(json['shift']),
      scale = json['scale']?.toDouble(),
      floating = json['floating'];
}

class ColourJson {
  double? r;
  double? g;
  double? b;
  double? a;

  ColourJson._(this.r, this.g, this.b, this.a);

  static ColourJson? fromJson(dynamic json) {
    if (json == null) {
      return null;
    } else if (json is List) {
      double r = json[0].toDouble();
      double g = json[1].toDouble();
      double b = json[2].toDouble();
      double? a;
      if (json.length == 4) {
        a = json[3].toDouble();
      }

      return ColourJson._(r, g, b, a);
    } else {
      json = json as Map;

      return ColourJson._(
        json['r']?.toDouble(),
        json['g']?.toDouble(),
        json['b']?.toDouble(),
        json['a']?.toDouble(),
      );
    }
  }
}

class VectorJson {
  final double x;
  final double y;

  VectorJson._(this.x, this.y);

  static VectorJson? fromJson(dynamic json) {
    if (json == null) {
      return null;
    } else if (json is List) {
      return VectorJson._(json[0].toDouble(), json[1].toDouble());
    } else {
      json = json as Map;
      return VectorJson._(json['x'].toDouble(), json['y'].toDouble());
    }
  }
}
