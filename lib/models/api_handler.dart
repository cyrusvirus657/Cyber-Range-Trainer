import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'persona.dart';

class ApiHandler {
  const ApiHandler();

  Future<List<Persona>> fetchPersonas() async {
    return personas;
  }
}

class MistralAPI {
  static const String _apiUrl =
      'https://api.mistral.ai/v1/chat/completions';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<String?> getApiKey() {
    return _storage.read(key: 'mistral_api_key');
  }

  Future<void> setApiKey(String key) {
    return _storage.write(key: 'mistral_api_key', value: key);
  }

  Future<String> callMistral(String prompt, String systemPrompt) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw StateError('Mistral API key is not set.');
    }

    final response = await http
        .post(
          Uri.parse(_apiUrl),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'mistral-medium',
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Mistral API returned ${response.statusCode}: ${response.body}',
        Uri.parse(_apiUrl),
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected Mistral API response format.');
    }

    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const FormatException('Mistral API response contained no choices.');
    }

    final firstChoice = choices.first;
    if (firstChoice is! Map<String, dynamic>) {
      throw const FormatException('Unexpected Mistral API choice format.');
    }

    final message = firstChoice['message'];
    if (message is! Map<String, dynamic>) {
      throw const FormatException('Mistral API response contained no message.');
    }

    final content = message['content'];
    if (content is! String) {
      throw const FormatException('Mistral API response contained no message.');
    }

    return content;
  }
}
