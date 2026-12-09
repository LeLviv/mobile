import 'package:material_ui/material_ui.dart';

import '../../core/network/surveys_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

class SurveysScreen extends StatefulWidget {
  const SurveysScreen({super.key});

  @override
  State<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends State<SurveysScreen> {
  List<SurveyModel> _surveys = const [];
  bool _isLoading = true;
  String? _error;
  int? _votingSurveyId;

  @override
  void initState() {
    super.initState();
    _loadSurveys();
  }

  Future<void> _loadSurveys() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final token = await TokenStorage().read();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Потрібна авторизація';
      });
      return;
    }

    final result = await SurveysService.fetchSurveys(token);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _surveys = result.items;
      _error = result.error;
    });
  }

  Future<void> _vote(int surveyId, int choice) async {
    if (_votingSurveyId != null) return;
    final token = await TokenStorage().read();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Потрібна авторизація')));
      return;
    }

    setState(() => _votingSurveyId = surveyId);
    final result = await SurveysService.vote(
      token: token,
      surveyId: surveyId,
      choice: choice,
    );
    if (!mounted) return;
    setState(() => _votingSurveyId = null);

    if (result.success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Голос зараховано')));
      await _loadSurveys();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Помилка голосування')),
      );
    }
  }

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
                'Опитування',
                style: TextStyle(
                  fontFamily: 'Neucha',
                  fontSize: 32,
                  color: AppColors.homePrimary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.homePrimary),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black87, fontSize: 15),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadSurveys,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.homePrimary,
                foregroundColor: AppColors.homeOnPrimary,
              ),
              child: const Text('Спробувати знову'),
            ),
          ],
        ),
      );
    }

    if (_surveys.isEmpty) {
      return const Center(
        child: Text(
          'Наразі активних опитувань немає',
          style: TextStyle(color: Colors.black54, fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.homePrimary,
      onRefresh: _loadSurveys,
      child: ListView.separated(
        itemCount: _surveys.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final survey = _surveys[index];
          return _SurveyCard(
            survey: survey,
            isVoting: _votingSurveyId == survey.id,
            onVote: (choice) => _vote(survey.id, choice),
          );
        },
      ),
    );
  }
}

class _SurveyCard extends StatelessWidget {
  final SurveyModel survey;
  final bool isVoting;
  final ValueChanged<int> onVote;

  const _SurveyCard({
    required this.survey,
    required this.isVoting,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final totalVotes = survey.options.fold<int>(
      0,
      (sum, o) => sum + o.votesCount,
    );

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
          Text(
            survey.title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.homePrimary,
            ),
          ),
          if (survey.question.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              survey.question,
              style: const TextStyle(
                fontSize: 14,
                height: 1.35,
                color: Colors.black87,
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (final opt in survey.options) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: isVoting ? null : () => onVote(opt.position),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.homeBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.homePrimary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          opt.option,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        totalVotes > 0
                            ? '${opt.votesCount} (${((opt.votesCount / totalVotes) * 100).round()}%)'
                            : '${opt.votesCount}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
