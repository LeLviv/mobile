class ChatMessage {
  final String text;
  final bool isUser;

  const ChatMessage({required this.text, required this.isUser});

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    text: json['text'] as String,
    isUser: (json['role'] as String?) == 'user',
  );

  Map<String, dynamic> toJson() => {
    'text': text,
    'role': isUser ? 'user' : 'bot',
  };
}