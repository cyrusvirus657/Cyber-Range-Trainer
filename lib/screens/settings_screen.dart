import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/api_handler.dart';
import '../models/local_llm.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiKeyController = TextEditingController();
  final TextEditingController _ollamaUrlController = TextEditingController();
  final MistralAPI _mistralApi = MistralAPI();
  bool _trainingReminders = true;
  bool _hapticFeedback = true;
  bool _isLoadingApiKey = true;
  bool _isSavingApiKey = false;
  bool _obscureApiKey = true;
  bool _hasApiKey = false;
  bool _isLoadingOllamaUrl = true;
  bool _isSavingOllamaUrl = false;
  String? _apiKeyError;
  String? _ollamaUrlError;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
    _loadOllamaUrl();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _ollamaUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadOllamaUrl() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final url =
          preferences.getString('ollama_base_url') ?? LocalLLM.defaultBaseUrl;
      if (!mounted) return;
      setState(() {
        _ollamaUrlController.text = url;
        _isLoadingOllamaUrl = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _ollamaUrlError = 'Could not load the Ollama server URL: $error';
        _isLoadingOllamaUrl = false;
      });
    }
  }

  Future<void> _saveOllamaUrl() async {
    final value = _ollamaUrlController.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasScheme ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      setState(
        () => _ollamaUrlError = 'Enter a valid http:// or https:// server URL.',
      );
      return;
    }

    setState(() {
      _isSavingOllamaUrl = true;
      _ollamaUrlError = null;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString('ollama_base_url', value);
      if (!saved) {
        throw StateError('The Ollama server URL could not be saved.');
      }
      if (!mounted) return;
      setState(() => _isSavingOllamaUrl = false);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _ollamaUrlError = 'Could not save the Ollama server URL: $error';
        _isSavingOllamaUrl = false;
      });
    }
  }

  Future<void> _loadApiKey() async {
    try {
      final apiKey = await _mistralApi.getApiKey();
      if (!mounted) return;
      setState(() {
        _apiKeyController.text = apiKey ?? '';
        _hasApiKey = apiKey?.isNotEmpty ?? false;
        _isLoadingApiKey = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _apiKeyError = 'Could not read the saved API key: $error';
        _isLoadingApiKey = false;
      });
    }
  }

  Future<void> _saveApiKey() async {
    final apiKey = _apiKeyController.text.trim();
    if (apiKey.isEmpty) {
      setState(() => _apiKeyError = 'Enter a Mistral API key before saving.');
      return;
    }

    setState(() {
      _isSavingApiKey = true;
      _apiKeyError = null;
    });

    try {
      await _mistralApi.setApiKey(apiKey);
      if (!mounted) return;
      setState(() {
        _hasApiKey = true;
        _isSavingApiKey = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _apiKeyError = 'Could not save the API key: $error';
        _isSavingApiKey = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Text(
            'Preferences',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Make your training experience your own.',
            style: TextStyle(color: Color(0xFF9BA9B8)),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_active_outlined,
                    color: Color(0xFF38D9A9),
                  ),
                  title: const Text('Training reminders'),
                  subtitle: const Text('Get a nudge to keep your momentum'),
                  value: _trainingReminders,
                  onChanged: (value) {
                    setState(() => _trainingReminders = value);
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.vibration_rounded,
                    color: Color(0xFF67A8FF),
                  ),
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('Use subtle vibration in the app'),
                  value: _hapticFeedback,
                  onChanged: (value) {
                    setState(() => _hapticFeedback = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'AI SERVICES',
            style: TextStyle(
              color: Color(0xFF8493A2),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Mistral API key',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _hasApiKey
                        ? 'Your key is stored securely on this device.'
                        : 'Add a key to use the cloud assistant.',
                    style: const TextStyle(
                      color: Color(0xFF9BA9B8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _apiKeyController,
                    obscureText: _obscureApiKey,
                    enabled: !_isLoadingApiKey && !_isSavingApiKey,
                    decoration: InputDecoration(
                      labelText: 'API key',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscureApiKey ? 'Show key' : 'Hide key',
                        onPressed: () {
                          setState(() => _obscureApiKey = !_obscureApiKey);
                        },
                        icon: Icon(
                          _obscureApiKey
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (_apiKeyError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _apiKeyError!,
                      style: const TextStyle(color: Color(0xFFFF8A80)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _isLoadingApiKey || _isSavingApiKey
                        ? null
                        : _saveApiKey,
                    child: _isLoadingApiKey || _isSavingApiKey
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save API key'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Ollama server URL',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use 10.0.2.2 for an Android emulator or your server’s LAN address on a physical device.',
                    style: TextStyle(
                      color: Color(0xFF9BA9B8),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _ollamaUrlController,
                    enabled: !_isLoadingOllamaUrl && !_isSavingOllamaUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Server URL',
                      hintText: 'http://10.0.2.2:11434',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_ollamaUrlError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _ollamaUrlError!,
                      style: const TextStyle(color: Color(0xFFFF8A80)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _isLoadingOllamaUrl || _isSavingOllamaUrl
                        ? null
                        : _saveOllamaUrl,
                    child: _isLoadingOllamaUrl || _isSavingOllamaUrl
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save server URL'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'ABOUT',
            style: TextStyle(
              color: Color(0xFF8493A2),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.shield_outlined,
                color: Color(0xFF38D9A9),
              ),
              title: Text('Cyber Range Trainer'),
              subtitle: Text('Version 1.0.0 · Learn safely, defend confidently'),
            ),
          ),
        ],
      ),
    );
  }
}
