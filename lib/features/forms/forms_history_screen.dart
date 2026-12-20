import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/network/complaints_service.dart';
import '../../core/network/surveys_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import 'form_history_detail_screen.dart';
import 'widgets/form_page_scaffold.dart';

enum FormHistoryStatus { inReview, completed, returned }

enum FormHistoryFilter { all, complaints, surveys }

class FormHistoryItem {
  final FormHistoryFilter type;
  final String category;
  final String title;
  final String description;
  final String dateText;
  final DateTime? sortDate;
  final FormHistoryStatus status;
  final String? photoUrl;

  const FormHistoryItem({
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    required this.dateText,
    required this.status,
    this.sortDate,
    this.photoUrl,
  });
}

class FormsHistoryScreen extends StatefulWidget {
  const FormsHistoryScreen({super.key});

  @override
  State<FormsHistoryScreen> createState() => _FormsHistoryScreenState();
}

class _FormsHistoryScreenState extends State<FormsHistoryScreen> {
  final TokenStorage _tokenStorage = TokenStorage();
  FormHistoryFilter _selectedFilter = FormHistoryFilter.all;
  List<FormHistoryItem> _items = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final isEn = LocaleController.instance.isEnglish;
    final token = await _tokenStorage.read();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = isEn
            ? 'Please sign in to view history'
            : 'Увійдіть, щоб переглянути історію';
      });
      return;
    }

    final results = await Future.wait([
      ComplaintsService.fetchMyComplaints(token),
      SurveysService.fetchMySurveys(token),
    ]);
    if (!mounted) return;

    final complaintsRes =
        results[0] as ({List<ComplaintModel> items, String? error});
    final surveysRes = results[1] as ({List<SurveyModel> items, String? error});

    final mapped = <FormHistoryItem>[
      ...complaintsRes.items.map((c) => _mapComplaint(c, isEn)),
      ...surveysRes.items.map((s) => _mapSurvey(s, isEn)),
    ];

    mapped.sort((a, b) {
      int statusRank(FormHistoryStatus s) => switch (s) {
        FormHistoryStatus.inReview => 0,
        FormHistoryStatus.returned => 1,
        FormHistoryStatus.completed => 2,
      };
      final rankDiff = statusRank(a.status).compareTo(statusRank(b.status));
      if (rankDiff != 0) return rankDiff;

      final ad = a.sortDate;
      final bd = b.sortDate;
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });

    final error = (complaintsRes.error != null && surveysRes.error != null)
        ? complaintsRes.error
        : null;

    setState(() {
      _items = mapped;
      _isLoading = false;
      _error = error;
    });
  }

  FormHistoryItem _mapComplaint(ComplaintModel c, bool isEn) {
    final status = switch (c.status.toUpperCase()) {
      'COMPLETED' || 'RESOLVED' || 'DONE' => FormHistoryStatus.completed,
      'RETURNED' || 'REJECTED' => FormHistoryStatus.returned,
      _ => FormHistoryStatus.inReview,
    };

    String title = c.title?.trim() ?? '';
    String description = c.complaint.trim();

    if (title.isEmpty && description.isNotEmpty) {
      final lines = description
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      if (lines.length > 1) {
        title = lines.first;
        description = lines.skip(1).join('\n');
      } else {
        title = lines.first;
      }
    }

    if (title.isEmpty) {
      title = '#${c.id}';
    }

    return FormHistoryItem(
      type: FormHistoryFilter.complaints,
      category: isEn ? 'Complaints' : 'Скарги',
      title: title,
      description: description,
      dateText: _formatDate(c.createdAt),
      sortDate: c.createdAt,
      status: status,
      photoUrl: c.photoUrl,
    );
  }

  FormHistoryItem _mapSurvey(SurveyModel s, bool isEn) {
    String description = s.question;
    if (s.userChoice != null) {
      final chosen = s.options
          .where((o) => o.position == s.userChoice)
          .firstOrNull;
      if (chosen != null && chosen.option.isNotEmpty) {
        description = isEn
            ? '${s.question}\nYour choice: ${chosen.option}'
            : '${s.question}\nВаш вибір: ${chosen.option}';
      }
    }
    return FormHistoryItem(
      type: FormHistoryFilter.surveys,
      category: isEn ? 'Surveys' : 'Опитування',
      title: s.title,
      description: description,
      dateText: _formatDate(s.endTime),
      sortDate: s.endTime,
      status: FormHistoryStatus.completed,
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d.$m.$y / $hh:$mm';
  }

  List<FormHistoryItem> get _filteredItems {
    if (_selectedFilter == FormHistoryFilter.all) return _items;
    return _items.where((item) => item.type == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isEn = LocaleController.instance.isEnglish;
    final items = _filteredItems;

    return FormPageScaffold(
      title: AppStrings.formsHistoryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilterBar(
            selected: _selectedFilter,
            isEn: isEn,
            onSelected: (filter) => setState(() => _selectedFilter = filter),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null && _items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _loadHistory,
                          child: Text(isEn ? 'Retry' : 'Спробувати знову'),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: items.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 120),
                              Center(
                                child: Text(
                                  isEn
                                      ? 'No entries yet'
                                      : 'Тут поки немає записів',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 14),
                            itemBuilder: (context, index) =>
                                _HistoryCard(item: items[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final FormHistoryFilter selected;
  final bool isEn;
  final ValueChanged<FormHistoryFilter> onSelected;

  const _FilterBar({
    required this.selected,
    required this.isEn,
    required this.onSelected,
  });

  String _label(FormHistoryFilter filter) => switch (filter) {
    FormHistoryFilter.all => AppStrings.formsHistoryFilterAll,
    FormHistoryFilter.complaints => AppStrings.formsHistoryFilterComplaints,
    FormHistoryFilter.surveys => AppStrings.formsHistoryFilterSurveys,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: FormHistoryFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = FormHistoryFilter.values[index];
          final isSelected = filter == selected;
          return ChoiceChip(
            label: Text(_label(filter)),
            selected: isSelected,
            onSelected: (_) => onSelected(filter),
            showCheckmark: false,
            selectedColor: AppColors.homePrimary,
            backgroundColor: AppColors.homeCard,
            side: BorderSide(
              color: isSelected ? AppColors.homePrimary : Colors.black12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimens.fieldRadiusPill),
            ),
            labelStyle: TextStyle(
              color: isSelected ? AppColors.homeOnPrimary : Colors.black87,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final FormHistoryItem item;

  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FormHistoryDetailScreen(item: item)),
      ),
      child: FormCard(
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
                FormHistoryStatusBadge(status: item.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FormHistoryStatusBadge extends StatelessWidget {
  final FormHistoryStatus status;

  const FormHistoryStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      FormHistoryStatus.inReview => (
        AppStrings.formsHistoryStatusInReview,
        AppColors.statusInReview,
      ),
      FormHistoryStatus.completed => (
        AppStrings.formsHistoryStatusCompleted,
        AppColors.statusCompleted,
      ),
      FormHistoryStatus.returned => (
        AppStrings.formsHistoryStatusReturned,
        AppColors.statusReturned,
      ),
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
