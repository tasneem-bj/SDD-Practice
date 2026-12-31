import 'dart:io';

import 'package:dio/dio.dart';

/// Why a request failed, in the terms a screen needs to show it.
sealed class ApiError implements Exception {
  const ApiError();

  /// Turns anything thrown during a request into an [ApiError].
  factory ApiError.from(Object error) {
    if (error is ApiError) return error;
    if (error is! DioException) return const UnknownError();

    final response = error.response;
    if (response == null) {
      return _isConnectionProblem(error)
          ? const NoConnection()
          : const UnknownError();
    }

    final body = response.data;
    if (body is! Map) return const UnknownError();
    if (response.statusCode == 422) return _fieldErrors(body['errors']);

    final code = body['code'];
    final message = body['message'];
    if (code is String && message is String && message.isNotEmpty) {
      return ApiMessage(code: code, message: message);
    }
    return const UnknownError();
  }

  static bool _isConnectionProblem(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      _ => error.error is IOException,
    };
  }

  static ApiError _fieldErrors(Object? errors) {
    final messages = <String, String>{};
    if (errors is Map) {
      for (final MapEntry(key: field, value: list) in errors.entries) {
        if (field is String && list is List && list.firstOrNull is String) {
          messages[field] = list.first as String;
        }
      }
    }
    return messages.isEmpty ? const UnknownError() : FieldErrors(messages);
  }
}

/// `422`: the first message for each field.
class FieldErrors extends ApiError {
  const FieldErrors(this.messages);

  final Map<String, String> messages;
}

/// An error with a `code` and a message in Arabic, ready to show.
class ApiMessage extends ApiError {
  const ApiMessage({required this.code, required this.message});

  final String code;
  final String message;
}

/// No connection, or no answer in time.
class NoConnection extends ApiError {
  const NoConnection();
}

class UnknownError extends ApiError {
  const UnknownError();
}
