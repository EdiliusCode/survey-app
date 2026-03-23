import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/questions_data.dart';
import '../models/department.dart';
import '../models/survey_history.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../services/excel_service.dart';
import '../services/history_service.dart';
import '../services/localization_service.dart';
import 'result_screen.dart';

class SurveyScreen extends StatefulWidget {
  final Department department;

  const SurveyScreen({super.key, required this.department});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  late List<Question> _questions;
  final Map<String, dynamic> _answers = {};
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = false;
  final DateTime _auditDate = DateTime.now();
  bool _hasPreviousAnswers = false;

  @override
  void initState() {
    super.initState();
    _questions =
        getQuestionsByDepartment(widget.department.id)[widget.department.id] ??
        [];
    // Listen to locale changes
    LocalizationService().localeNotifier.addListener(_onLocaleChanged);

    // Vérifier s'il y a déjà des réponses pour ce département et cette date
    _checkForPreviousAnswers();
  }

  @override
  void dispose() {
    LocalizationService().localeNotifier.removeListener(_onLocaleChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onLocaleChanged() {
    setState(() {});
  }

  Future<void> _checkForPreviousAnswers() async {
    final hasPrevious = await HistoryService.hasDepartmentSurveyForDate(
      widget.department.name,
      _auditDate,
    );

    if (mounted) {
      setState(() {
        _hasPreviousAnswers = hasPrevious;
      });

      if (_hasPreviousAnswers) {
        _showOverwriteConfirmation();
      }
    }
  }

  void _showOverwriteConfirmation() {
    final isEnglish = LocalizationService().isEnglish;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEnglish ? 'Previous Survey Found' : 'Survey Précédent Trouvé',
        ),
        content: Text(
          isEnglish
              ? 'A survey for this department on ${_auditDate.toString().split(' ')[0]} already exists. Do you want to overwrite it?'
              : 'Un survey pour ce département le ${_auditDate.toString().split(' ')[0]} existe déjà. Voulez-vous l\'écraser ?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Charger les réponses précédentes
              _loadPreviousAnswers();
            },
            child: Text(isEnglish ? 'Load Previous' : 'Charger Précédent'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Continuer avec un nouveau survey
            },
            child: Text(isEnglish ? 'Start New' : 'Nouveau Survey'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadPreviousAnswers() async {
    final history = await HistoryService.getSurveyHistoryByDepartment(
      widget.department.name,
    );
    final previousSurvey = history.firstWhere(
      (survey) =>
          survey.submittedAt.day == _auditDate.day &&
          survey.submittedAt.month == _auditDate.month &&
          survey.submittedAt.year == _auditDate.year,
      orElse: () => SurveyHistory(
        id: '',
        departmentName: '',
        submittedAt: DateTime.now(),
        questionsCount: 0,
        filePath: '',
        answers: {},
        auditDate: '',
      ),
    );

    if (previousSurvey.id.isNotEmpty) {
      setState(() {
        _answers.clear();
        _answers.addAll(previousSurvey.answers);
      });
    }
  }

  void _nextPage() {
    if (_currentPage < _questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submitSurvey();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submitSurvey() async {
    setState(() => _isLoading = true);

    try {
      // Generate Excel file
      String filePath = await ExcelService.exportSurveyToExcel(
        widget.department.name,
        _questions,
        _answers,
      );

      // Save to history
      final survey = SurveyHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        departmentName: widget.department.name,
        submittedAt: DateTime.now(),
        questionsCount: _questions.length,
        filePath: filePath,
        answers: _answers,
        auditDate: _auditDate.toString().split(' ')[0],
      );

      await HistoryService.saveSurvey(survey);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                ResultScreen(
                  departmentName: widget.department.name,
                  filePath: filePath,
                  questions: _questions,
                  answers: _answers,
                  auditDate: _auditDate.toString().split(' ')[0],
                ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${LocalizationService().isEnglish ? "Error" : "Erreur"}: $e',
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = LocalizationService().isEnglish;

    return Scaffold(
      body: Column(
        children: [
          // En-tête moderne avec gradient
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 10,
              16,
              20,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Back button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Department icon
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.department.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Department name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryColor,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'NOVAREA',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.department.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Language toggle button
                    GestureDetector(
                      onTap: () => LocalizationService().toggleLanguage(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.language, color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              isEnglish ? 'FR' : 'EN',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.swap_horiz,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 14,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Progress indicator
                SurveyProgressIndicator(
                  current: _currentPage + 1,
                  total: _questions.length,
                ),
              ],
            ),
          ),

          // Questions with page view
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                return _buildQuestionPage(_questions[index], index);
              },
            ),
          ),

          // Navigation buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.textLight.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: OutlinedButton.icon(
                          onPressed: _previousPage,
                          icon: const Icon(Icons.arrow_back),
                          label: Text(isEnglish ? 'Previous' : 'Précédent'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: _currentPage > 0 ? 1 : 2,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: AppTheme.primaryGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                _currentPage == _questions.length - 1
                                    ? Icons.check
                                    : Icons.arrow_forward,
                              ),
                        label: Text(
                          _currentPage == _questions.length - 1
                              ? (isEnglish ? 'Submit' : 'Soumettre')
                              : (isEnglish ? 'Next' : 'Suivant'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Footer
          const AppFooter(),
        ],
      ),
    );
  }

  Widget _buildQuestionPage(Question question, int index) {
    final isEnglish = LocalizationService().isEnglish;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question number badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '${isEnglish ? "Question" : "Question"} ${_currentPage + 1}/${_questions.length}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.1, end: 0),

          const SizedBox(height: 20),

          // Question text
          Text(
            question.text,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
              height: 1.3,
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 100.ms),

          const SizedBox(height: 28),

          // Answer widget
          _buildAnswerWidget(question),
        ],
      ),
    );
  }

  Widget _buildAnswerWidget(Question question) {
    switch (question.type) {
      case QuestionType.singleChoice:
        return _buildSingleChoice(question);
      case QuestionType.yesNo:
        return _buildYesNoChoice(question);
      case QuestionType.text:
        return _buildTextInput(question);
      case QuestionType.rating:
        return _buildRating(question);
      case QuestionType.multipleChoice:
        return _buildMultipleChoice(question);
    }
  }

  Widget _buildSingleChoice(Question question) {
    final answers = question.predefinedAnswers ?? [];

    return Column(
      children: answers.asMap().entries.map((entry) {
        final answer = entry.value;
        final isSelected = _answers[question.id] == answer;

        return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _answers[question.id] = answer;
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.dividerColor,
                        width: isSelected ? 2 : 1.5,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryColor.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? Colors.white
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textLight,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: AppTheme.primaryColor,
                                )
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            answer,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 300.ms, delay: (entry.key * 80).ms)
            .slideX(
              begin: 0.05,
              end: 0,
              duration: 300.ms,
              delay: (entry.key * 80).ms,
            );
      }).toList(),
    );
  }

  Widget _buildYesNoChoice(Question question) {
    final isEnglish = LocalizationService().isEnglish;
    final answers = isEnglish
        ? ['Yes', 'No', 'Partially', 'N/A']
        : ['Oui', 'Non', 'Partiellement', 'N/A'];

    return Column(
      children: [
        // Yes/No row
        Row(
          children: answers.take(2).map((answer) {
            final isSelected = _answers[question.id] == answer;
            final isYes = answer == (isEnglish ? 'Yes' : 'Oui');

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: isYes ? 6 : 0,
                  left: isYes ? 0 : 6,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _answers[question.id] = answer;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isYes
                                  ? AppTheme.successColor
                                  : AppTheme.errorColor)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? (isYes
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor)
                              : AppTheme.dividerColor,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isYes ? Icons.check_circle : Icons.cancel,
                            size: 40,
                            color: isSelected
                                ? Colors.white
                                : (isYes
                                      ? AppTheme.successColor
                                      : AppTheme.errorColor),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            answer,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),

        // Other options
        Row(
          children: answers.skip(2).map((answer) {
            final isSelected = _answers[question.id] == answer;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: answer == answers[2] ? 6 : 0,
                  left: answer == answers[2] ? 0 : 6,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _answers[question.id] = answer;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withValues(alpha: 0.1)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.dividerColor,
                          width: isSelected ? 2 : 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          answer,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppTheme.primaryColor
                                : AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTextInput(Question question) {
    final isEnglish = LocalizationService().isEnglish;

    return TextFormField(
      initialValue: _answers[question.id] ?? '',
      onChanged: (value) {
        setState(() {
          _answers[question.id] = value;
        });
      },
      maxLines: 5,
      decoration: InputDecoration(
        hintText: isEnglish
            ? 'Enter your answer...'
            : 'Entrez votre réponse...',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.all(18),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildRating(Question question) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final rating = index + 1;
        final isSelected = _answers[question.id] == rating;

        return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _answers[question.id] = rating;
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.dividerColor,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      '$rating',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 200.ms, delay: (index * 50).ms)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1, 1),
              duration: 200.ms,
              delay: (index * 50).ms,
            );
      }),
    );
  }

  Widget _buildMultipleChoice(Question question) {
    final answers = question.predefinedAnswers ?? [];
    final selectedAnswers = _answers[question.id] as List<String>? ?? [];

    return Column(
      children: answers.asMap().entries.map((entry) {
        final answer = entry.value;
        final isSelected = selectedAnswers.contains(answer);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                setState(() {
                  final current = List<String>.from(selectedAnswers);
                  if (current.contains(answer)) {
                    current.remove(answer);
                  } else {
                    current.add(answer);
                  }
                  _answers[question.id] = current;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryColor.withValues(alpha: 0.1)
                      : Colors.white,
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.dividerColor,
                    width: isSelected ? 2 : 1.5,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: isSelected
                            ? AppTheme.primaryColor
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.textLight,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        answer,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ).animate().fadeIn(duration: 300.ms, delay: (entry.key * 80).ms);
      }).toList(),
    );
  }
}
