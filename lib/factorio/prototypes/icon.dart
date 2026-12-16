part of 'prototypes.dart';

typedef Vector = VectorJson;

class Icon {
  static final Map<ExpectedIconSize, Icon> _unknownIcons = {
    for (var size in ExpectedIconSize.values)
      size: Icon._withoutQuality([IconData._unknownIcon(size)]),
  };

  final List<IconData> iconData;

  @override
  final int hashCode;

  final Map<Quality, Icon> _cachedQualityIcons;
  late final Icon _iconWithoutQuality;

  Icon._withoutQuality(Iterable<IconData> iconData)
    : iconData = List.unmodifiableOf(iconData),
      hashCode = createHashFromOrderedIterable(iconData),
      _cachedQualityIcons = {} {
    _iconWithoutQuality = this;
  }

  Icon._withQuality(
    Iterable<IconData> iconData,
    this._cachedQualityIcons,
    this._iconWithoutQuality,
  ) : iconData = List.unmodifiableOf(iconData),
      hashCode = createHashFromOrderedIterable(iconData);

  factory Icon.fromJsonObject(
    PrototypeWithIconJson json,
    ExpectedIconSize expectedSize,
  ) {
    if (!json.hasIcon) {
      return _unknownIcons[expectedSize]!;
    } else if (json.icon != null) {
      return Icon._withoutQuality([
        IconData._singleIcon(json.icon!, json.iconSize, expectedSize),
      ]);
    } else {
      return Icon._withoutQuality(
        json.icons!.map(
          (iconDataJson) => IconData.fromJsonObject(iconDataJson, expectedSize),
        ),
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      super == other || (other is Icon && hashCode == other.hashCode);

  Icon withQuality(Quality quality) {
    if (quality.drawSpriteByDefault) {
      return _cachedQualityIcons.putIfAbsent(
        quality,
        () => Icon._withQuality(
          [..._iconWithoutQuality.iconData, ...quality.icon.iconData],
          _cachedQualityIcons,
          _iconWithoutQuality,
        ),
      );
    } else {
      return _iconWithoutQuality;
    }
  }
}

class IconData {
  static final Colour _defaultTint = Colour(1, 1, 1, 1);
  static final Vector _defaultShift = VectorJson(0, 0);

  final String icon;
  final int iconSize;
  final Colour tint;
  final Vector shift;
  final double scale;
  final bool floating;

  @override
  final int hashCode;

  IconData._({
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

  factory IconData._singleIcon(
    String icon,
    int? iconSize,
    ExpectedIconSize expectedSize,
  ) {
    iconSize ??= ExpectedIconSize.other.size;

    return IconData._(
      icon: icon,
      iconSize: iconSize,
      tint: _defaultTint,
      shift: _defaultShift,
      scale: (expectedSize.size.toDouble() / 2) / iconSize,
      floating: false,
    );
  }

  factory IconData.fromJsonObject(
    IconDataJson json,
    ExpectedIconSize expectedIconSize,
  ) {
    int iconSize = json.iconSize ?? ExpectedIconSize.other.size;
    double scale =
        json.scale ?? (expectedIconSize.size.toDouble() / 2) / iconSize;

    return IconData._(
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

  IconData._unknownIcon(ExpectedIconSize expectedIconSize)
    : this._(
        icon: '__core__/graphics/icons/unknown.png',
        iconSize: ExpectedIconSize.other.size,
        tint: _defaultTint,
        shift: _defaultShift,
        scale:
            (ExpectedIconSize.other.size.toDouble() / 2) /
            expectedIconSize.size,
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

enum ExpectedIconSize {
  starMapIcon(512),
  technology(256),
  achievement(128),
  itemGroup(128),
  other(64),
  smallIcon(32);

  final int size;

  const ExpectedIconSize(this.size);
}
