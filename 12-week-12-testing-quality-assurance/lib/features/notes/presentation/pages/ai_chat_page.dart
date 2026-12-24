import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ai_chat_providers.dart';

class ChatMessage {
  ChatMessage({required this.text, required this.isUser});
  String text;
  final bool isUser;
}

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _controller = TextEditingController();
  final _messages = <ChatMessage>[];
  bool _isStreaming = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _configureApiKey() async {
    final service = ref.read(aiServiceProvider);
    final existing = await service.getApiKey() ?? '';
    if (!mounted) return;
    final keyCtrl = TextEditingController(text: existing);

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Atur Gemini API Key'),
          content: TextField(
            controller: keyCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'API Key (disimpan di Secure Storage)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      );

      if (saved == true) {
        await service.saveApiKey(keyCtrl.text);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('API Key tersimpan aman.')),
          );
        }
      }
    } finally {
      keyCtrl.dispose();
    }
  }

  Future<void> _sendMessage() async {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty || _isStreaming) return;

    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: prompt, isUser: true));
      _messages.add(ChatMessage(text: '', isUser: false));
      _isStreaming = true;
    });

    try {
      final stream = ref.read(aiServiceProvider).askStream(prompt);
      await for (final chunk in stream) {
        if (!mounted) return;
        setState(() => _messages.last.text += chunk);
      }
      if (mounted && _messages.last.text.isEmpty) {
        setState(() => _messages.removeLast());
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.removeLast());
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Layanan AI Sibuk'),
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _isStreaming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten Catatan AI'),
        actions: [
          IconButton(
            key: const ValueKey('btn-api-key'),
            icon: const Icon(Icons.vpn_key),
            tooltip: 'Atur API Key',
            onPressed: _configureApiKey,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isStreaming) const LinearProgressIndicator(),
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text('Tanyakan ide atau ringkasan catatan ke AI'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, index) {
                      final msg = _messages[index];
                      return Align(
                        alignment: msg.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: msg.isUser
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(msg.text.isEmpty ? '...' : msg.text),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('ai-chat-input'),
                    controller: _controller,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'Tulis pertanyaan untuk AI...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const ValueKey('ai-chat-send'),
                  onPressed: _isStreaming ? null : _sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
