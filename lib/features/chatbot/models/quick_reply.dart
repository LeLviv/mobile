class QuickReply {
  final String id;
  final String text;

  const QuickReply({required this.id, required this.text});

  factory QuickReply.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final text = json['text'];
    if (id == null || text is! String) {
      throw const FormatException('QuickReply: invalid "id" or "text"');
    }
    return QuickReply(id: id.toString(), text: text);
  }
}
