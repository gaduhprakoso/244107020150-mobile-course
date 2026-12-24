import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/providers.dart';

class _CountingAdapter implements HttpClientAdapter {
  var requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    return ResponseBody.fromString(
      '{"request":$requestCount}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('InMemoryCacheInterceptor', () {
    test('caches GET until the 60-second TTL expires', () async {
      // Arrange
      final adapter = _CountingAdapter();
      var now = DateTime.utc(2026, 12, 24);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(InMemoryCacheInterceptor(clock: () => now));

      // Act
      final first = await dio.get<Map<String, dynamic>>('/posts');
      final cached = await dio.get<Map<String, dynamic>>('/posts');

      // Assert
      expect(adapter.requestCount, 1);
      expect(cached.data, first.data);

      // Act
      now = now.add(const Duration(seconds: 60));
      final expired = await dio.get<Map<String, dynamic>>('/posts');

      // Assert
      expect(adapter.requestCount, 2);
      expect(expired.data, {'request': 2});
      dio.close();
    });

    test('bypasses POST and streaming GET requests', () async {
      // Arrange
      final adapter = _CountingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter
        ..interceptors.add(InMemoryCacheInterceptor());

      // Act
      await dio.post('/generate', data: {'prompt': 'test'});
      await dio.post('/generate', data: {'prompt': 'test'});
      for (var i = 0; i < 2; i++) {
        final response = await dio.get<ResponseBody>(
          '/events',
          options: Options(responseType: ResponseType.stream),
        );
        await response.data!.stream.drain();
      }

      // Assert
      expect(adapter.requestCount, 4);
      dio.close();
    });
  });
}
