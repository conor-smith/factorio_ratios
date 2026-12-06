import 'package:factorio_ratios/factorio/prototypes/prototypes.dart';

part 'fluid_wrapper.dart';
part 'item_wrapper.dart';

abstract class PrototypeWrapper implements Comparable<PrototypeWrapper> {
  Prototype get prototype;

  int _compareToWithoutQuality(PrototypeWrapper other) {
    var otherComparison = prototype.order.compareTo(other.prototype.order);

    if (otherComparison == 0) {
      return prototype.name.compareTo(other.prototype.name);
    } else {
      return otherComparison;
    }
  }

  @override
  int compareTo(PrototypeWrapper other) {
    if (other is PrototypeWithQuality) {
      return -other.compareTo(this);
    } else {
      return _compareToWithoutQuality(other);
    }
  }
}

abstract class PrototypeWithQuality extends PrototypeWrapper {
  final Quality quality;

  PrototypeWithQuality(this.quality);

  @override
  int compareTo(PrototypeWrapper other) {
    if (prototype == other.prototype && other is PrototypeWithQuality) {
      if (quality == other.quality) {
        return 0;
      }

      var nextQuality = quality.next;
      while (nextQuality != null) {
        if (nextQuality == other.quality) {
          return -1;
        } else {
          nextQuality = nextQuality.next;
        }
      }

      var otherNextQuality = other.quality.next;
      while (otherNextQuality != null) {
        if (otherNextQuality == quality) {
          return 1;
        } else {
          otherNextQuality = otherNextQuality.next;
        }
      }

      return 0;
    } else {
      return _compareToWithoutQuality(other);
    }
  }
}
