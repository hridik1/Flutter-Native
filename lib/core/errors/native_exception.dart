class NativePlatformException implements Exception {
  final String code;
  final String message;
  final dynamic details;

  const NativePlatformException({
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() => 'NativePlatformException($code): $message';
}
