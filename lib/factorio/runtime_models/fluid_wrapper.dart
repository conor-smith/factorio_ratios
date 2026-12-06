part of 'runtime_models.dart';

class FluidWrapper extends PrototypeWrapper {
  @override
  final Fluid prototype;

  final double temperature;

  FluidWrapper(this.prototype, this.temperature);
}
