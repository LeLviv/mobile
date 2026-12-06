import '../models/quick_reply.dart';

class ChatDefaults {
  static const greeting =
      'допоможу вам скласти план на день, заповнити форму, '
      'чи розібратися у додатку';

  static const quickReplies = [
    QuickReply(id: 'weekend', text: 'Куди піти на вихідних?'),
    QuickReply(id: 'form', text: 'Допоможи заповнити форму'),
  ];
}
