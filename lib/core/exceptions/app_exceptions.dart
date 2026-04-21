sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.debugInfo,
  });

  final String message;
  final String? debugInfo;

  @override
  String toString() => 'AppException($runtimeType): $message';
}

class NetworkException extends AppException {
  const NetworkException({
    super.message = '無法連線，請檢查網路設定',
    super.debugInfo,
  });
}

class ServerException extends AppException {
  const ServerException({
    required this.statusCode,
    super.message = '伺服器暫時無法回應，請稍後再試',
    super.debugInfo,
  });

  final int statusCode;
}

class AuthException extends AppException {
  const AuthException({
    super.message = '請先登入後再使用此功能',
    super.debugInfo,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = '找不到該資源',
    super.debugInfo,
  });
}

class ConflictException extends AppException {
  const ConflictException({
    super.message = '操作衝突',
    super.debugInfo,
  });
}

class ValidationException extends AppException {
  const ValidationException({
    super.message = '資料驗證失敗',
    super.debugInfo,
    this.fieldErrors,
  });

  final Map<String, String>? fieldErrors;
}

class TimeoutException extends AppException {
  const TimeoutException({
    super.message = '請求逾時，請稍後再試',
    super.debugInfo,
  });
}

class UnknownException extends AppException {
  const UnknownException({
    super.message = '發生錯誤，請稍後再試',
    super.debugInfo,
  });
}
