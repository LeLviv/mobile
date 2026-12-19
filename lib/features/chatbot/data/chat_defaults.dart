import '../../../core/localization/locale_controller.dart';
import '../models/quick_reply.dart';

class ChatDefaults {
  static String get greeting => LocaleController.instance.isEnglish
      ? 'I can help you plan your day, fill out a form, '
            'or navigate the app'
      : 'допоможу вам скласти план на день, заповнити форму, '
            'чи розібратися у додатку';

  static List<QuickReply> get quickReplies =>
      LocaleController.instance.isEnglish
      ? const [
          QuickReply(id: 'weekend', text: 'Where to go this weekend?'),
          QuickReply(id: 'form', text: 'Help me fill out a form'),
        ]
      : const [
          QuickReply(id: 'weekend', text: 'Куди піти на вихідних?'),
          QuickReply(id: 'form', text: 'Допоможи заповнити форму'),
        ];
}
