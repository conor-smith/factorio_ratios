part of 'data_dump.dart';

class IconDataJson implements JsonObject {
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

  @override
  Map<String, dynamic> toJson() => {
    'icon': icon,
    'icon_size': iconSize,
    'tint': tint?.toJson(),
    'shift': shift?.toJson(),
    'scale': scale,
    'floating': floating,
  };
}

class ColourJson implements JsonObject {
  double? r;
  double? g;
  double? b;
  double? a;

  ColourJson._(this.r, this.g, this.b, this.a);

  static ColourJson? fromJson(dynamic json) {
    if (json is List) {
      double r = json[0].toDouble();
      double g = json[1].toDouble();
      double b = json[2].toDouble();
      double? a;
      if (json.length == 4) {
        a = json[3].toDouble();
      }

      return ColourJson._(r, g, b, a);
    } else if (json is Map) {
      return ColourJson._(
        json['r']?.toDouble(),
        json['g']?.toDouble(),
        json['b']?.toDouble(),
        json['a']?.toDouble(),
      );
    } else {
      return null;
    }
  }

  @override
  Map<String, dynamic> toJson() => {'r': r, 'g': g, 'b': b, 'a': a};
}

class VectorJson implements JsonObject {
  final double x;
  final double y;

  @override
  final int hashCode;

  VectorJson(this.x, this.y) : hashCode = x.hashCode + y.hashCode;

  static VectorJson? fromJson(dynamic json) {
    if (json == null) {
      return null;
    } else if (json is List) {
      return VectorJson(json[0].toDouble(), json[1].toDouble());
    } else {
      json = json as Map;
      return VectorJson(json['x'].toDouble(), json['y'].toDouble());
    }
  }

  @override
  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  @override
  bool operator ==(Object other) =>
      super == other || (other is VectorJson && x == other.x && y == other.y);
}
