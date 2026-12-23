import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AiService {
  AiService({Dio? dio, FlutterSecureStorage? storage})
    : _dio = dio ?? Dio(),
      _storage = storage ?? const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _keyName = 'gemini_api_key';
  static const systemPrompt =
      'Kamu asisten catatan pribadi yang ringkas, membantu merangkum atau '
      'mengembangkan ide catatan dalam Bahasa Indonesia maksimal 3 paragraf.';

  Future<void> saveApiKey(String key) =>
      _storage.write(key: _keyName, value: key.trim());

  Future<String?> getApiKey() => _storage.read(key: _keyName);

  Stream<String> askStream(String userPrompt) async* {
    final apiKey = (await getApiKey())?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception(
        'API key belum diatur. Ketuk ikon kunci di pojok kanan atas.',
      );
    }

    final url =
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash:streamGenerateContent?alt=sse&key=$apiKey';

    try {
      final response = await _dio.post<ResponseBody>(
        url,
        options: Options(
          responseType: ResponseType.stream,
          headers: {'Content-Type': 'application/json'},
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
        data: jsonEncode({
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt},
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': userPrompt},
              ],
            },
          ],
        }),
      );

      final stream = response.data?.stream;
      if (stream == null) throw Exception('Respons AI kosong.');

      final lines = stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final line in lines) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty || payload == '[DONE]') continue;

        final json = jsonDecode(payload) as Map<String, dynamic>;
        final candidates = json['candidates'] as List<dynamic>?;
        if (candidates == null || candidates.isEmpty) continue;
        for (final candidate in candidates) {
          if (candidate is! Map<String, dynamic>) continue;
          final content = candidate['content'];
          if (content is! Map<String, dynamic>) continue;
          final parts = content['parts'];
          if (parts is! List<dynamic>) continue;
          for (final part in parts) {
            if (part is! Map<String, dynamic>) continue;
            final text = part['text'];
            if (text is String && text.isNotEmpty) yield text;
          }
        }
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      throw Exception(
        code == 400 || code == 403
            ? 'API key tidak valid atau kuota habis ($code).'
            : 'Layanan AI sedang sibuk/offline. Gunakan mode catatan offline.',
      );
    }
  }
}
