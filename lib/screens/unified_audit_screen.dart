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

class UnifiedAuditScreen extends StatefulWidget {
  const UnifiedAuditScreen({super.key});

  @override
  State<UnifiedAuditScreen> createState() => _UnifiedAuditScreenState();
}

class _UnifiedAuditScreenState extends State<UnifiedAuditScreen> {
  DateTime _selectedDate = DateTime.now();
  final Map<String, Map<String, String>> _answers = {};
  bool _isLoading = false;
  final Map<String, List<Question>> _departmentQuestions = {};
  final Map<String, String> _selectedQuestions = {};
  Map<String, Map<String, String>> _previousAnswers = {};

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _loadPreviousAudits();
    LocalizationService().localeNotifier.addListener(_onLocaleChanged);
  }

  Future<void> _loadPreviousAudits() async {
    final history = await HistoryService.getSurveyHistory();
    final Map<String, Map<String, String>> previous = {};

    for (final survey in history) {
      if (survey.submittedAt.year == _selectedDate.year &&
          survey.submittedAt.month == _selectedDate.month &&
          survey.submittedAt.day == _selectedDate.day) {
        for (final entry in survey.answers.entries) {
          final keyParts = entry.key.split('_');
          if (keyParts.length >= 2) {
            final deptId = _getDepartmentIdFromName(survey.departmentName);
            if (deptId != null) {
              previous[deptId] ??= {};
              previous[deptId]![entry.key] = entry.value.toString();
            }
          }
        }
      }
    }

    setState(() {
      _previousAnswers = previous;
    });
  }

  String? _getDepartmentIdFromName(String departmentName) {
    for (final dept in departments) {
      if (dept.name == departmentName) {
        return dept.id;
      }
    }
    return null;
  }

  void _loadQuestions() {
    for (final dept in departments) {
      final questions = getQuestionsByDepartment(dept.id)[dept.id] ?? [];
      _departmentQuestions[dept.id] = questions;
      if (questions.isNotEmpty) {
        _selectedQuestions[dept.id] = questions.first.id;
      }
    }
  }

  @override
  void dispose() {
    LocalizationService().localeNotifier.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    setState(() {});
  }

  void _showOverwriteConfirmation({
    required Department dept,
    required String questionId,
    required VoidCallback onConfirm,
  }) {
    final isEnglish = LocalizationService().isEnglish;
    final previousAnswer = _previousAnswers[dept.id]?[questionId] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEnglish ? 'Question Already Audited' : 'Question Déjà Audité',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEnglish
                  ? 'This question has been audited for ${dept.name} on ${_selectedDate.toString().split(' ')[0]}.'
                  : 'Cette question a été auditée pour ${dept.name} le ${_selectedDate.toString().split(' ')[0]}.',
            ),
            const SizedBox(height: 8),
            Text(
              isEnglish
                  ? 'Previous answer: $previousAnswer'
                  : 'Réponse précédente: $previousAnswer',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish
                  ? 'Do you want to overwrite with a new audit?'
                  : 'Voulez-vous écraser avec un nouvel audit?',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isEnglish ? 'Cancel' : 'Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: Text(isEnglish ? 'No' : 'Non'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: Text(isEnglish ? 'Yes' : 'Oui'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  int get _answeredCount {
    int count = 0;
    for (final deptId in _answers.keys) {
      if (_answers[deptId]?.isNotEmpty == true) {
        count++;
      }
    }
    return count;
  }

  Future<void> _submitAudit() async {
    if (_answeredCount != departments.length) {
      final isEnglish = LocalizationService().isEnglish;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Please answer all questions'
                : 'Veuillez répondre à toutes les questions',
          ),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final allQuestions = <Question>[];
      final allAnswers = <String, dynamic>{};

      for (final dept in departments) {
        final questionId = _selectedQuestions[dept.id];
        final question = _departmentQuestions[dept.id]?.firstWhere(
          (q) => q.id == questionId,
          orElse: () => _departmentQuestions[dept.id]!.first,
        );

        if (question != null) {
          allQuestions.add(question);
          final answer = _answers[dept.id]?[question.id] ?? '';
          allAnswers['${dept.id}_${question.id}'] = {
            'department': dept.name,
            'question': question.text,
            'checkType': question.checkType ?? 'N/A',
            'auditHeader': question.auditHeader ?? 'N/A',
            'answer': answer,
          };
        }
      }

      String filePath = await ExcelService.exportUnifiedAuditToExcel(
        departments,
        _departmentQuestions,
        _selectedQuestions,
        _answers,
        _selectedDate,
      );

      final survey = SurveyHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        departmentName: 'Unified Audit - All Departments',
        submittedAt: DateTime.now(),
        questionsCount: departments.length,
        filePath: filePath,
        answers: allAnswers,
        auditDate: _selectedDate.toString().split(' ')[0],
      );

      await HistoryService.saveSurvey(survey);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                ResultScreen(
                  departmentName: 'Unified Audit',
                  filePath: filePath,
                  questions: allQuestions,
                  answers: allAnswers,
                  auditDate: _selectedDate.toString().split(' ')[0],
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
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_month,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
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
                            isEnglish ? 'Unified Audit' : 'Audit Unifié',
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
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.language,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isEnglish ? 'FR' : 'EN',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.swap_horiz,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.event, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _selectedDate.toString().split(' ')[0],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: departments.length,
              itemBuilder: (context, index) {
                final dept = departments[index];
                final questions = _departmentQuestions[dept.id] ?? [];
                final selectedQId = _selectedQuestions[dept.id];
                final selectedQuestion = questions.isNotEmpty
                    ? questions.firstWhere(
                        (q) => q.id == selectedQId,
                        orElse: () => questions.first,
                      )
                    : null;
                final deptAnswers = _answers[dept.id] ?? {};
                final selectedAnswer = selectedQuestion != null
                    ? deptAnswers[selectedQuestion.id]
                    : null;

                return _DepartmentAuditCard(
                  department: dept,
                  questions: questions,
                  selectedQuestionId: selectedQId,
                  selectedAnswer: selectedAnswer,
                  auditDate: _selectedDate,
                  onQuestionChanged: (questionId) {
                    final hasPreviousAnswer =
                        _previousAnswers[dept.id] != null &&
                        _previousAnswers[dept.id]![questionId] != null;

                    if (hasPreviousAnswer) {
                      _showOverwriteConfirmation(
                        dept: dept,
                        questionId: questionId,
                        onConfirm: () {
                          setState(() {
                            _selectedQuestions[dept.id] = questionId;
                          });
                        },
                      );
                    } else {
                      setState(() {
                        _selectedQuestions[dept.id] = questionId;
                      });
                    }
                  },
                  onAnswerSelected: (answer) {
                    setState(() {
                      if (_answers[dept.id] == null) {
                        _answers[dept.id] = {};
                      }
                      _answers[dept.id]![selectedQuestion?.id ?? ''] = answer;
                    });
                  },
                  index: index,
                  previousAnswers: _previousAnswers[dept.id],
                );
              },
            ),
          ),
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
                //boutton d'enregistrement de l'audit effectuee a la date
                //une question est audite pour chaque departement a une date precise.
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _submitAudit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
                        //code by manuel DOUTI.
                        //23.03.2026 update code 
                      : const Icon(Icons.check_circle),
                  label: Text(
                    isEnglish
                        ? 'Submit All Audits (${_answeredCount}/${departments.length})'
                        : 'Soumettre tous les audits (${_answeredCount}/${departments.length})',
                  ),
                ),
              ),
            ),
          ),
          const AppFooter(),
        ],
      ),
    );
  }
}

class _DepartmentAuditCard extends StatelessWidget {
  final Department department;
  final List<Question> questions;
  final String? selectedQuestionId;
  final String? selectedAnswer;
  final DateTime auditDate;
  final Function(String) onQuestionChanged;
  final Function(String) onAnswerSelected;
  final int index;
  final Map<String, String>? previousAnswers;

  const _DepartmentAuditCard({
    required this.department,
    required this.questions,
    required this.selectedQuestionId,
    required this.selectedAnswer,
    required this.auditDate,
    required this.onQuestionChanged,
    required this.onAnswerSelected,
    required this.index,
    this.previousAnswers,
  });

  @override
  Widget build(BuildContext context) {
    final isEnglish = LocalizationService().isEnglish;

    final selectedQuestion = questions.isNotEmpty
        ? questions.firstWhere(
            (q) => q.id == selectedQuestionId,
            orElse: () => questions.first,
          )
        : null;

    final selectedQuestionIndex = selectedQuestion != null
        ? questions.indexOf(selectedQuestion)
        : -1;

    final answers =
        selectedQuestion?.predefinedAnswers ??
        ['Ok', 'Not Okay', 'In Progress'];

    return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withValues(alpha: 0.1),
                      AppTheme.primaryColor.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          department.icon,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            department.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            auditDate.toString().split(' ')[0],
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selectedAnswer != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: AppTheme.successColor,
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish
                          ? 'Select Question'
                          : 'Sélectionner une question',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.dividerColor),
                      ),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        title: Text(
                          selectedQuestion?.text ??
                              (isEnglish
                                  ? 'Select a question'
                                  : 'Sélectionner une question'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppTheme.primaryColor,
                        ),
                        children: questions.asMap().entries.map((entry) {
                          final questionIndex = entry.key;
                          final question = entry.value;
                          final isSelected = question.id == selectedQuestionId;
                          final hasPreviousAnswer =
                              previousAnswers != null &&
                              previousAnswers![question.id] != null &&
                              previousAnswers![question.id]!.isNotEmpty;

                          return InkWell(
                            onTap: () {
                              onQuestionChanged(question.id);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primaryColor.withValues(
                                        alpha: 0.1,
                                      )
                                    : (hasPreviousAnswer
                                          ? AppTheme.successColor.withValues(
                                              alpha: 0.05,
                                            )
                                          : null),
                                border: Border(
                                  top: BorderSide(
                                    color: AppTheme.dividerColor.withValues(
                                      alpha: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: hasPreviousAnswer
                                              ? AppTheme.successColor
                                                    .withValues(alpha: 0.2)
                                              : (isSelected
                                                    ? AppTheme.primaryColor
                                                    : AppTheme.primaryColor
                                                          .withValues(
                                                            alpha: 0.1,
                                                          )),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '${questionIndex + 1}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: hasPreviousAnswer
                                                  ? AppTheme.successColor
                                                  : (isSelected
                                                        ? Colors.white
                                                        : AppTheme
                                                              .primaryColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (question.checkType != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppTheme.primaryColor
                                                : AppTheme.primaryColor
                                                      .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            question.checkType!,
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? Colors.white
                                                  : AppTheme.primaryColor,
                                            ),
                                          ),
                                        ),
                                      if (question.checkType != null)
                                        const SizedBox(width: 8),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check,
                                          size: 16,
                                          color: AppTheme.primaryColor,
                                        ),
                                      if (hasPreviousAnswer && !isSelected)
                                        Icon(
                                          Icons.check_circle,
                                          size: 16,
                                          color: AppTheme.successColor
                                              .withValues(alpha: 0.7),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    question.text,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      color: hasPreviousAnswer
                                          ? AppTheme.textSecondary
                                          : AppTheme.textPrimary,
                                    ),
                                  ),
                                  if (question.auditHeader != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      question.auditHeader!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: hasPreviousAnswer
                                            ? AppTheme.textSecondary.withValues(
                                                alpha: 0.7,
                                              )
                                            : AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                  if (hasPreviousAnswer) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '${isEnglish ? "Previously audited" : "Déjà audité"}: ${previousAnswers![question.id]}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.successColor,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              if (selectedQuestion != null) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${selectedQuestionIndex + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              selectedQuestion.checkType ?? 'N/A',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                          if (selectedQuestion.auditHeader != null) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                selectedQuestion.auditHeader!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedQuestion.text,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Row(
                    children: answers.asMap().entries.map((entry) {
                      final answer = entry.value;
                      final isSelected = selectedAnswer == answer;

                      Color getColor() {
                        switch (answer.toLowerCase()) {
                          case 'ok':
                            return AppTheme.successColor;
                          case 'not okay':
                            return AppTheme.errorColor;
                          default:
                            return AppTheme.warningColor;
                        }
                      }

                      final color = getColor();

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: entry.key == 0 ? 0 : 4,
                            right: entry.key == answers.length - 1 ? 0 : 4,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => onAnswerSelected(answer),
                              borderRadius: BorderRadius.circular(10),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? color
                                      : color.withValues(alpha: 0.1),
                                  border: Border.all(
                                    color: isSelected
                                        ? color
                                        : color.withValues(alpha: 0.3),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    answer,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : color,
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
                ),
              ],
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 100).ms)
        .slideX(begin: 0.05, end: 0, duration: 300.ms, delay: (index * 100).ms);
  }
}
