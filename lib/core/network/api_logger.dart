import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs every Dio request, response and error to the console.
/// Added only in debug builds (see ApiProvider.init), so nothing is logged in release.
///
/// - The Authorization token is masked.
/// - Long strings (base64 photos, signatures) are shortened so the log stays readable.
/// - Long output is split into lines so Android logcat doesn't cut it off.
class ApiLogInterceptor extends Interceptor {
  static const _startKey = '_log_start';
  static const _maxStringLength = 300;
  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;

    final buffer = StringBuffer()
      ..writeln('┌── REQUEST ─────────────────────────────')
      ..writeln('│ ${options.method} ${options.uri}')
      ..writeln('│ Headers: ${_pretty(_maskHeaders(options.headers))}');
    if (options.data != null) {
      buffer.writeln('│ Body: ${_pretty(_bodyForLog(options.data))}');
    }
    buffer.write('└────────────────────────────────────────');
    _log(buffer.toString());

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final buffer = StringBuffer()
      ..writeln('┌── RESPONSE ${response.statusCode} · ${_elapsed(response.requestOptions)} ──────────')
      ..writeln('│ ${response.requestOptions.method} ${response.requestOptions.uri}')
      ..writeln('│ Body: ${_pretty(response.data)}')
      ..write('└────────────────────────────────────────');
    _log(buffer.toString());

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final buffer = StringBuffer()
      ..writeln('┌── ERROR ${err.response?.statusCode ?? ''} · ${_elapsed(err.requestOptions)} ──────────')
      ..writeln('│ ${err.requestOptions.method} ${err.requestOptions.uri}')
      ..writeln('│ Type: ${err.type.name}')
      ..writeln('│ Message: ${err.message}');
    if (err.response?.data != null) {
      buffer.writeln('│ Body: ${_pretty(err.response?.data)}');
    }
    buffer.write('└────────────────────────────────────────');
    _log(buffer.toString());

    handler.next(err);
  }

  // ─────────────────────────────────────────────

  String _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! int) return '';
    return '${DateTime.now().millisecondsSinceEpoch - start} ms';
  }

  Map<String, dynamic> _maskHeaders(Map<String, dynamic> headers) {
    return headers.map((key, value) {
      if (key.toLowerCase() == 'authorization' && value is String && value.length > 16) {
        return MapEntry(key, '${value.substring(0, 13)}…${value.substring(value.length - 4)}');
      }
      return MapEntry(key, value);
    });
  }

  dynamic _bodyForLog(dynamic data) {
    if (data is FormData) {
      return {
        'fields': {for (final f in data.fields) f.key: f.value},
        'files': [for (final f in data.files) '${f.key}: ${f.value.filename}'],
      };
    }
    return data;
  }

  /// Copies [value] with long strings shortened.
  dynamic _shorten(dynamic value) {
    if (value is String && value.length > _maxStringLength) {
      return '${value.substring(0, 40)}… (${value.length} chars)';
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _shorten(v)));
    }
    if (value is List) {
      return value.map(_shorten).toList();
    }
    return value;
  }

  String _pretty(dynamic data) {
    final value = _shorten(data);
    if (value is Map || value is List) {
      try {
        return _encoder.convert(value).replaceAll('\n', '\n│ ');
      } catch (_) {
        return value.toString();
      }
    }
    return value.toString();
  }

  void _log(String message) {
    // debugPrint with wrapWidth splits long lines; logcat drops text past ~1000 chars per line
    for (final line in message.split('\n')) {
      debugPrint(line, wrapWidth: 900);
    }
  }
}
