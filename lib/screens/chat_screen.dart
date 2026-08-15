import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/chart_data.dart';
import '../services/astrology_service.dart';

class ChatScreen extends StatefulWidget {
  final BirthProfile profile;
  final ChartBundle bundle;
  const ChatScreen({super.key, required this.profile, required this.bundle});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _isThinking = false;

  final List<ChatMessage> _messages = [
    const ChatMessage(
      sender: Sender.ai,
      tag: 'Based on your chart',
      text: 'Hi — I\'ve read your kundali. Ask me anything about career, '
          'relationships, timing, or what\'s active for you right now.',
    ),
  ];

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isThinking) return;

    setState(() {
      _messages.add(ChatMessage(sender: Sender.user, text: text));
      _isThinking = true;
      _controller.clear();
    });
    _scrollToBottom();

    // History excludes the message we just added locally — the backend gets
    // everything up to (not including) this turn, then the new question separately.
    final historyForRequest = _messages.sublist(0, _messages.length - 1);

    try {
      final reply = await AstrologyService.askQuestion(
        question: text,
        userName: widget.profile.name,
        chart: widget.bundle,
        history: historyForRequest,
      );
      setState(() {
        _messages.add(ChatMessage(sender: Sender.ai, tag: 'Based on your chart', text: reply));
      });
    } catch (_) {
      // Demo fallback so the screen is usable before a backend is wired up.
      setState(() {
        _messages.add(const ChatMessage(
          sender: Sender.ai,
          tag: 'Based on your chart',
          text: 'You\'re in a supportive Jupiter period right now — this tends to '
              'favor steady, deliberate moves over sudden ones. Want me to look at timing for something specific?',
        ));
      });
    } finally {
      setState(() => _isThinking = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.goldSoft, AppColors.sindoor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text('Graha'),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isThinking ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length) {
                    return const _ThinkingBubble();
                  }
                  return _Bubble(message: _messages[index]);
                },
              ),
            ),
            _ChatInput(controller: _controller, onSend: _send),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage message;
  const _Bubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == Sender.user;
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? AppColors.midnight3 : null,
          gradient: isUser
              ? null
              : LinearGradient(
                  colors: [AppColors.gold.withOpacity(0.16), AppColors.sindoor.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          border: isUser ? null : Border.all(color: AppColors.gold.withOpacity(0.25)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 14),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.tag != null) ...[
              Text(message.tag!.toUpperCase(), style: textTheme.labelSmall),
              const SizedBox(height: 5),
            ],
            Text(message.text, style: textTheme.bodyLarge?.copyWith(fontSize: 14.5)),
          ],
        ),
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold.withOpacity(0.25)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text('reading your chart…', style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

class _ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  const _ChatInput({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: const InputDecoration(hintText: 'Ask Graha something…'),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            onPressed: onSend,
            style: IconButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.midnight),
            icon: const Icon(Icons.arrow_upward),
          ),
        ],
      ),
    );
  }
}
