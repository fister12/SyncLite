import 'package:dio/dio.dart';
import 'package:streamsync_lite/core/constants/app_constants.dart';

abstract class Failure {
  final String message;
  final String? code;
  
  const Failure(this.message, {this.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code});
}

class ErrorHandler {
  static Failure handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    } else if (error is Exception) {
      return _handleException(error);
    } else {
      return UnknownFailure(
        error?.toString() ?? ErrorMessages.unknownError,
      );
    }
  }

  static Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(ErrorMessages.networkError);
      
      case DioExceptionType.badResponse:
        return _handleBadResponse(error);
      
      case DioExceptionType.cancel:
        return const UnknownFailure('Request cancelled');
      
      case DioExceptionType.connectionError:
        return const NetworkFailure(ErrorMessages.networkError);
      
      case DioExceptionType.badCertificate:
        return const NetworkFailure('SSL certificate error');
      
      case DioExceptionType.unknown:
        return const UnknownFailure(ErrorMessages.unknownError);
    }
  }

  static Failure _handleBadResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _extractErrorMessage(error.response?.data);
    
    switch (statusCode) {
      case 400:
        return ValidationFailure(message ?? ErrorMessages.validationError);
      case 401:
        return AuthFailure(message ?? ErrorMessages.authenticationError);
      case 403:
        return AuthFailure(message ?? 'Access forbidden');
      case 404:
        return ServerFailure(message ?? ErrorMessages.notFoundError);
      case 422:
        return ValidationFailure(message ?? 'Validation failed');
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerFailure(message ?? ErrorMessages.serverError);
      default:
        return ServerFailure(message ?? ErrorMessages.serverError);
    }
  }

  static Failure _handleException(Exception exception) {
    if (exception is FormatException) {
      return const ValidationFailure('Invalid data format');
    } else if (exception is TypeError) {
      return const UnknownFailure('Type error occurred');
    } else {
      return UnknownFailure(
        exception.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      // Try different common error message fields
      return data['message'] as String? ??
             data['error'] as String? ??
             data['detail'] as String? ??
             data['msg'] as String?;
    } else if (data is String) {
      return data;
    }
    return null;
  }

  static String getDisplayMessage(Failure failure) {
    if (failure is NetworkFailure) {
      return failure.message;
    } else if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is AuthFailure) {
      return failure.message;
    } else if (failure is ValidationFailure) {
      return failure.message;
    } else if (failure is CacheFailure) {
      return failure.message;
    } else {
      return failure.message;
    }
  }
}