class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException($code): $message';
}

class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class CameraException extends AppException {
  const CameraException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class FaceDetectionException extends AppException {
  const FaceDetectionException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class SkinAnalysisException extends AppException {
  const SkinAnalysisException({
    required super.message,
    super.code,
    super.originalError,
  });
}

class ApiException extends AppException {
  final int? statusCode;

  const ApiException({
    required super.message,
    this.statusCode,
    super.code,
    super.originalError,
  });
}

class DatabaseException extends AppException {
  const DatabaseException({
    required super.message,
    super.code,
    super.originalError,
  });
}
