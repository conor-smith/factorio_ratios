class FactorioException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const FactorioException(this.message, [this.cause]) : stackTrace = null;

  const FactorioException.withCause(
    String message,
    Object this.cause,
    StackTrace this.stackTrace,
  ) : message = '$message: Caused by "$cause" at $stackTrace';

  @override
  String toString() {
    var string = '${runtimeType.toString()}: $message';
    if (cause != null) {
      string += '\ncaused by $cause';
    }

    return string;
  }
}
