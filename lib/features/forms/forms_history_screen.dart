import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

enum FormHistoryStatus { inReview, completed, returned }

class FormHistoryItem {
  final String category;
  final String title;
  final String description;
  final String dateText;
  final FormHistoryStatus status;

  const FormHistoryItem({
    required this.category,
    required this.title,
    required this.description,
    required this.dateText,
    required this.status,
  });
}

class FormsHistoryScreen extends StatelessWidget {
  const FormsHistoryScreen({super.key});

  static const List<FormHistoryItem> _mockItems = [
    FormHistoryItem(
      category: 'Скарги',
      title: 'Яма на проспекті Чорновола',
      description: 'На проїжджій частині біля заїзду до ТЦ «Ашан» утворилася глибока вибоїна. Вона заважає руху транспорту та створює аварійну ситуацію, особливо ввечері, коли її погано видно...',
      dateText: '17 листопада 2026/ 12:30',
      status: FormHistoryStatus.inReview,
    ),
    FormHistoryItem(
      category: 'Опитування',
      title: 'Якість обслуговування у ЦНАП',
      description: 'Оцінив роботу адміністраторів на 5/5. Оформлював закордонний паспорт — усе пройшло швидко, без черг та затримок за попереднім записом...',
      dateText: '12 жовтня 2026/ 18:23',
      status: FormHistoryStatus.completed,
    ),
    FormHistoryItem(
      category: 'Звернення',
      title: 'Ремонт лавки у парку «Знесіння»',
      description: 'Запит повернуто: не вказано точного місця розташування. Будь ласка, додайте геолокацію або найближчий орієнтир, щоб комунальні служби могли знайти об’єкт...',
      dateText: '8 грудня 2026/ 12:30',
      status: FormHistoryStatus.returned,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.homePrimary,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Історія форм',
                style: TextStyle(
                  fontFamily: 'Neucha',
                  fontSize: 32,
                  color: AppColors.homePrimary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: _mockItems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) =>
                      _HistoryCard(item: _mockItems[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final FormHistoryItem item;

  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.homeCard,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.homeShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                item.category,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.title,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              height: 1.35,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                item.dateText,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const Spacer(),
              _StatusBadge(status: item.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final FormHistoryStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      FormHistoryStatus.inReview => ('розглядається', const Color(0xFFF5C518)),
      FormHistoryStatus.completed => ('виконано', const Color(0xFF2ECC71)),
      FormHistoryStatus.returned => ('повернуто', const Color(0xFFE74C3C)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
