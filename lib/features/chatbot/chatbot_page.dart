import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'controller/chat_controller.dart';
import 'data/chat_repository.dart';
import 'data/chat_repository_factory.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input.dart';
import 'widgets/leo_header.dart';
import 'widgets/quick_reply_button.dart';
import 'widgets/typing_indicator.dart';

class ChatbotPage extends StatefulWidget {
  final ChatRepository? repository;

  const ChatbotPage({super.key, this.repository});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  late final ChatController _chat;
  late final ChatRepository _repository;
  late final bool _ownsRepository;
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.repository == null;
    _repository = widget.repository ?? createChatRepository();
    _chat = ChatController(_repository)
      ..addListener(_scrollToBottom)
      ..init();
  }

  @override
  void dispose() {
    _chat.removeListener(_scrollToBottom);
    _chat.dispose();
    if (_ownsRepository) _repository.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(String raw) {
    final text = raw.trim();
    if (text.isEmpty || _chat.isTyping) return;
    _textController.clear();
    _chat.send(text);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      appBar: AppBar(
        backgroundColor: AppColors.chatBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.primary,
          ),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _chat,
          builder: (context, _) {
            final showQuickReplies = _chat.messages.isEmpty;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      const LeoHeader(),
                      if (_chat.greeting != null)
                        ChatBubble.text(_chat.greeting!, isUser: false),
                      if (showQuickReplies) ...[
                        const SizedBox(height: 28),
                        for (final q in _chat.quickReplies) ...[
                          Center(
                            child: QuickReplyButton(
                              text: q.text,
                              onTap: () => _send(q.text),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ],
                      for (final m in _chat.messages) ...[
                        const SizedBox(height: 12),
                        ChatBubble.text(m.text, isUser: m.isUser),
                      ],
                      if (_chat.isTyping) ...[
                        const SizedBox(height: 12),
                        const ChatBubble(
                          isUser: false,
                          child: TypingIndicator(),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: ChatInput(
                    controller: _textController,
                    onSubmitted: _send,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}