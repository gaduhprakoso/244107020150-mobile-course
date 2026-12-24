import 'package:dio/dio.dart';

final Dio dioClient = Dio()..interceptors.add(InMemoryCacheInterceptor());

class InMemoryCacheInterceptor extends Interceptor {
  static const _maxEntries = 100;

  InMemoryCacheInterceptor({
    this.ttl = const Duration(seconds: 60),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration ttl;
  final DateTime Function() _clock;
  final Map<String, _CachedResponse> _cache = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_isCacheable(options)) {
      handler.next(options);
      return;
    }

    final key = _cacheKey(options);
    final cached = _cache[key];
    if (cached == null) {
      handler.next(options);
      return;
    }

    if (!cached.expiresAt.isAfter(_clock())) {
      _cache.remove(key);
      handler.next(options);
      return;
    }

    handler.resolve(cached.toResponse(options));
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final statusCode = response.statusCode;
    if (_isCacheable(response.requestOptions) &&
        statusCode != null &&
        statusCode >= 200 &&
        statusCode < 300 &&
        response.data is! ResponseBody &&
        response.data is! Stream) {
      _store(
        _cacheKey(response.requestOptions),
        _CachedResponse(
          data: response.data,
          statusCode: statusCode,
          statusMessage: response.statusMessage,
          headers: response.headers,
          expiresAt: _clock().add(ttl),
        ),
      );
    }

    handler.next(response);
  }

  bool _isCacheable(RequestOptions options) =>
      options.method.toUpperCase() == 'GET' &&
      options.responseType != ResponseType.stream;

  String _cacheKey(RequestOptions options) {
    const relevantHeaders = [
      'accept',
      'accept-language',
      'authorization',
      'cookie',
    ];
    final headerKey = relevantHeaders
        .map((name) {
          final values = options.headers.entries
              .where((entry) => entry.key.toLowerCase() == name)
              .map((entry) => entry.value.toString())
              .join(',');
          return '$name=$values';
        })
        .join('&');
    return '${options.uri}|$headerKey';
  }

  void _store(String key, _CachedResponse response) {
    final now = _clock();
    _cache.removeWhere((_, entry) => !entry.expiresAt.isAfter(now));
    if (_cache.length >= _maxEntries && !_cache.containsKey(key)) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = response;
  }
}

class _CachedResponse {
  const _CachedResponse({
    required this.data,
    required this.statusCode,
    required this.statusMessage,
    required this.headers,
    required this.expiresAt,
  });

  final dynamic data;
  final int statusCode;
  final String? statusMessage;
  final Headers headers;
  final DateTime expiresAt;

  Response<dynamic> toResponse(RequestOptions options) => Response<dynamic>(
    requestOptions: options,
    data: data,
    statusCode: statusCode,
    statusMessage: statusMessage,
    headers: headers,
  );
}
