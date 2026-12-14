import 'dart:convert';

import 'package:http/http.dart' as http;

class LocalLLM {
  static const String defaultBaseUrl = 'http://10.0.2.2:11434';
  static final Uri _defaultBaseUri = Uri.parse(defaultBaseUrl);

  static Future<String> callOllama(
    String prompt,
    String systemPrompt, {
    Uri? baseUri,
  }) async {
    final endpoint = (baseUri ?? _defaultBaseUri).resolve('/api/chat');
    final response = await http
        .post(
          endpoint,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': 'mistral',
            'stream': false,
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw http.ClientException(
        'Ollama returned ${response.statusCode}: ${response.body}',
        endpoint,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected Ollama response format.');
    }

    final message = decoded['message'];
    if (message is! Map<String, dynamic>) {
      throw const FormatException('Ollama response contained no message.');
    }

    final content = message['content'];
    if (content is! String) {
      throw const FormatException('Ollama response contained no message text.');
    }

    return content.trim();
  }

  static Future<bool> isOllamaAvailable({Uri? baseUri}) async {
    final endpoint = (baseUri ?? _defaultBaseUri).resolve('/api/tags');
    final response = await http
        .get(endpoint)
        .timeout(const Duration(seconds: 3));
    return response.statusCode == 200;
  }
}
