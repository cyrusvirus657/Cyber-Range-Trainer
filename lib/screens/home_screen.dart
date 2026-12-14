import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/api_handler.dart';
import '../models/local_llm.dart';
import '../models/persona.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MistralAPI _api = MistralAPI();
  final TextEditingController _promptController = TextEditingController();
  final List<Persona> _personas = personas;
  Persona? _selectedPersona;
  String _response = '';
  String _localModelStatus = 'Checking for Ollama...';
  bool _isLoading = false;
  bool _isLocalModelAvailable = false;
  bool _useLocalModel = false;
  Uri _ollamaBaseUri = Uri.parse(LocalLLM.defaultBaseUrl);

  @override
  void initState() {
    super.initState();
    if (_personas.isNotEmpty) {
      _selectedPersona = _personas.first;
    }
    _loadOllamaSettingsAndCheck();
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _loadOllamaSettingsAndCheck() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedUrl = preferences.getString('ollama_base_url');
      final baseUri = Uri.parse(savedUrl ?? LocalLLM.defaultBaseUrl);
      if (!baseUri.hasScheme || baseUri.host.isEmpty) {
        throw const FormatException('Ollama server URL is invalid.');
      }
      if (mounted) {
        setState(() => _ollamaBaseUri = baseUri);
      }
      final isAvailable = await LocalLLM.isOllamaAvailable(baseUri: baseUri);
      if (!mounted) return;

      setState(() {
        _isLocalModelAvailable = isAvailable;
        _useLocalModel = isAvailable;
        _localModelStatus = isAvailable
            ? 'Ollama is available on this network.'
            : 'Ollama is not reachable at the configured address.';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isLocalModelAvailable = false;
        _useLocalModel = false;
        _localModelStatus = 'Ollama is unavailable: $error';
      });
    }
  }

  Future<void> _sendPrompt() async {
    final prompt = _promptController.text.trim();
    final persona = _selectedPersona;
    if (prompt.isEmpty || persona == null || _isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _response = '';
    });

    try {
      final result = _useLocalModel
          ? await LocalLLM.callOllama(
              prompt,
              persona.systemPrompt,
              baseUri: _ollamaBaseUri,
            )
          : await _api.callMistral(prompt, persona.systemPrompt);
      if (!mounted) return;
      setState(() => _response = result);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _response = 'Error: $error');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
    if (mounted) {
      await _loadOllamaSettingsAndCheck();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cyber Range Trainer',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<Persona>(
                value: _selectedPersona,
                decoration: const InputDecoration(
                  labelText: 'Choose a training persona',
                  border: OutlineInputBorder(),
                ),
                dropdownColor: const Color(0xFF131B25),
                items: _personas.map((persona) {
                  return DropdownMenuItem<Persona>(
                    value: persona,
                    child: Row(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            persona.avatarPath,
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person_outline,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(persona.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (persona) {
                  setState(() => _selectedPersona = persona);
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _promptController,
                minLines: 2,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'Ask a cybersecurity training question...',
                  filled: true,
                  fillColor: const Color(0xFF131B25),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF243140)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF243140)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.offline_bolt_outlined, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Use local Ollama model',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Switch(
                    value: _useLocalModel,
                    onChanged: _isLocalModelAvailable
                        ? (value) => setState(() => _useLocalModel = value)
                        : null,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 28, bottom: 8),
                child: Text(
                  _localModelStatus,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF9BA9B8),
                    fontSize: 12,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _isLoading ? null : _sendPrompt,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_isLoading ? 'Thinking...' : 'Send'),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _response.isEmpty && !_isLoading
                        ? const Center(
                            child: Text(
                              'Your response will appear here.',
                              style: TextStyle(color: Color(0xFF9BA9B8)),
                            ),
                          )
                        : SingleChildScrollView(
                            child: SelectableText(
                              _isLoading ? 'Preparing your response...' : _response,
                              style: const TextStyle(
                                height: 1.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
