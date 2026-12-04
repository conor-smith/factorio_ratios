part of 'prototypes.dart';

typedef Vector = VectorJson;

class IconData {
  static final Colour _defaultTint = Colour(1, 1, 1, 1);
  static final Vector _defaultShift = VectorJson(0, 0);

  static final Map<int, IconData> _unknownIcons = Map.unmodifiableOf({
    for (var size in const [
      ExpectedIconSize.smallIcon,
      ExpectedIconSize.other,
      ExpectedIconSize.itemGroup,
      ExpectedIconSize.achievement,
      ExpectedIconSize.technology,
      ExpectedIconSize.starMapIcon,
    ])
      size: IconData._unknownIcon(size),
  });

  final String icon;
  final int iconSize;
  final Colour tint;
  final Vector shift;
  final double scale;
  final bool floating;

  @override
  final int hashCode;

  static List<IconData> fromPrototypeJson(
    PrototypeWithIconJson prototype,
    int expectedIconSize,
  ) {
    if (!prototype.hasIcon) {
      return List.unmodifiableOf([IconData.unknownIcon(expectedIconSize)]);
    } else if (prototype.icons != null) {
      return List.unmodifiableOf(
        prototype.icons!.map(
          (iconDataJson) =>
              IconData.fromJsonObject(iconDataJson, expectedIconSize),
        ),
      );
    } else {
      String icon = prototype.icon!;
      int iconSize = prototype.iconSize ?? ExpectedIconSize.other;
      double scale = (expectedIconSize.toDouble() / 2) / iconSize;

      return List.unmodifiableOf([
        IconData(
          icon: icon,
          iconSize: iconSize,
          tint: _defaultTint,
          shift: _defaultShift,
          scale: scale,
          floating: false,
        ),
      ]);
    }
  }

  IconData({
    required this.icon,
    required this.iconSize,
    required this.tint,
    required this.shift,
    required this.scale,
    required this.floating,
  }) : hashCode =
           icon.hashCode +
           iconSize.hashCode +
           tint.hashCode +
           shift.hashCode +
           scale.hashCode +
           floating.hashCode;

  factory IconData.fromJsonObject(IconDataJson json, int expectedIconSize) {
    int iconSize = json.iconSize ?? ExpectedIconSize.other;
    double scale = json.scale ?? (expectedIconSize.toDouble() / 2) / iconSize;

    return IconData(
      icon: json.icon,
      iconSize: iconSize,
      tint: json.tint != null
          ? Colour.fromJsonObject(json.tint!)
          : _defaultTint,
      shift: json.shift ?? _defaultShift,
      scale: scale,
      floating: json.floating ?? false,
    );
  }

  factory IconData.unknownIcon(int expectedIconSize) {
    var iconData = _unknownIcons[expectedIconSize];

    if (iconData == null) {
      throw FactorioException(
        'No unknown icon exists for icon size $expectedIconSize',
      );
    } else {
      return iconData;
    }
  }

  IconData._unknownIcon(int expectedIconSize)
    : this(
        icon: '__core__/graphics/icons/unknown.png',
        iconSize: ExpectedIconSize.other,
        tint: _defaultTint,
        shift: _defaultShift,
        scale: (ExpectedIconSize.other.toDouble() / 2) / expectedIconSize,
        floating: false,
      );

  @override
  bool operator ==(Object other) =>
      super == other ||
      (other is IconData &&
          icon == other.icon &&
          iconSize == other.iconSize &&
          tint == other.tint &&
          shift == other.shift &&
          scale == other.scale &&
          floating == other.floating);
}

class Colour {
  final double r;
  final double g;
  final double b;
  final double a;

  @override
  final int hashCode;

  Colour(this.r, this.g, this.b, this.a)
    : hashCode = r.hashCode + g.hashCode * 2 + b.hashCode * 4 + a.hashCode * 8;

  factory Colour.fromJsonObject(ColourJson json) {
    double r = json.r ?? 0;
    double g = json.g ?? 0;
    double b = json.b ?? 0;
    double a = json.a ?? 1;

    if (r > 1 || g > 1 || b > 1 || a > 1) {
      r /= 255;
      g /= 255;
      b /= 255;
      a /= 255;
    }

    return Colour(r, g, b, a);
  }

  @override
  bool operator ==(Object other) =>
      super == other ||
      (other is Colour &&
          r == other.r &&
          g == other.g &&
          b == other.b &&
          a == other.a);
}

abstract final class ExpectedIconSize {
  static const int starMapIcon = 512;
  static const int technology = 256;
  static const int achievement = 128;
  static const int itemGroup = 128;
  static const int other = 64;
  static const int smallIcon = 32;
}
