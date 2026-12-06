class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({required this.text, required this.isUser});

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final text = json['text'];
    if (text is! String) {
      throw const FormatException(
        'ChatMessage: "text" is missing or not a string',
      );
    }
    return ChatMessage(text: text, isUser: json['role'] == 'user');
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'role': isUser ? 'user' : 'bot',
  };
}
