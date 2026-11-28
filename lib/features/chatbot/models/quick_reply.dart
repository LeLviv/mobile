class QuickReply {
  final String id;
  final String text;

  const QuickReply({required this.id, required this.text});

  factory QuickReply.fromJson(Map<String, dynamic> json) => QuickReply(
    id: json['id'].toString(),
    text: json['text'] as String,
  );
}