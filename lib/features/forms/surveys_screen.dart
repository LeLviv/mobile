import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/network/surveys_service.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_message.dart';
import 'widgets/form_page_scaffold.dart';

class SurveysScreen extends StatefulWidget {
  const SurveysScreen({super.key});

  @override
  State<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends State<SurveysScreen> {
  List<SurveyModel> _surveys = const [];
  Map<int, int?> _userChoices = const {};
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
        _error = AppStrings.authRequired;
      });
      return;
    }

    final results = await Future.wait([
      SurveysService.fetchSurveys(token),
      SurveysService.fetchMySurveys(token),
    ]);
    if (!mounted) return;

    final allResult = results[0];
    final myResult = results[1];
    final userChoices = <int, int?>{
      for (final s in myResult.items) s.id: s.userChoice,
    };

    final sorted = [...allResult.items]
      ..sort((a, b) {
        final aVoted = userChoices.containsKey(a.id);
        final bVoted = userChoices.containsKey(b.id);
        if (aVoted == bVoted) return 0;
        return aVoted ? 1 : -1;
      });

    setState(() {
      _isLoading = false;
      _surveys = sorted;
      _userChoices = userChoices;
      _error = allResult.error;
    });
  }

  Future<void> _vote(int surveyId, int choice) async {
    if (_votingSurveyId != null) return;
    final token = await TokenStorage().read();
    if (!mounted) return;
    if (token == null || token.isEmpty) {
      showAppMessage(
        context,
        AppStrings.authRequired,
        variant: AppMessageVariant.errorThreePaws,
      );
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
      await showAppMessage(context, AppStrings.surveyVoteSuccess);
      await _loadSurveys();
    } else {
      showAppMessage(
        context,
        result.error ?? AppStrings.surveyVoteError,
        variant: AppMessageVariant.errorThreePaws,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPageScaffold(
      title: AppStrings.surveysTitle,
      child: _buildBody(),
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
              child: Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    if (_surveys.isEmpty) {
      return Center(
        child: Text(
          AppStrings.surveysEmpty,
          style: TextStyle(color: Colors.black54, fontSize: 15),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.homePrimary,
      onRefresh: _loadSurveys,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _surveys.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final survey = _surveys[index];
          final hasVoted = _userChoices.containsKey(survey.id);
          return _SurveyCard(
            survey: survey,
            hasVoted: hasVoted,
            userChoice: _userChoices[survey.id],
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
  final bool hasVoted;
  final int? userChoice;
  final bool isVoting;
  final ValueChanged<int> onVote;

  const _SurveyCard({
    required this.survey,
    required this.hasVoted,
    required this.userChoice,
    required this.isVoting,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final totalVotes = survey.options.fold<int>(
      0,
      (sum, o) => sum + o.votesCount,
    );

    return FormCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  survey.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.homePrimary,
                  ),
                ),
              ),
              if (hasVoted) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.statusCompleted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppStrings.surveyVotedBadge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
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
            Builder(
              builder: (context) {
                final isChosen = hasVoted && userChoice == opt.position;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isChosen
                        ? AppColors.homePrimary.withValues(alpha: 0.1)
                        : AppColors.homeBackground,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: (isVoting || hasVoted)
                          ? null
                          : () => onVote(opt.position),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isChosen
                                ? AppColors.homePrimary
                                : AppColors.homePrimary.withValues(alpha: 0.25),
                            width: isChosen ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                opt.option,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isChosen
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: hasVoted && !isChosen
                                      ? Colors.black54
                                      : Colors.black87,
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
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
