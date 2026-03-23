import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../models/survey_history.dart';
import '../models/department.dart';
import '../services/history_service.dart';
import '../services/localization_service.dart';
import '../data/questions_data.dart';
import '../services/excel_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<SurveyHistory> _history = [];
  List<SurveyHistory> _filteredHistory = [];
  bool _isLoading = true;
  String _selectedDepartment = 'Tous';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadHistory();
    LocalizationService().localeNotifier.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    LocalizationService().localeNotifier.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    setState(() {});
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await HistoryService.getSurveyHistory();
    setState(() {
      _history = history;
      _filteredHistory = history;
      _isLoading = false;
    });
  }

  void _filterHistory() {
    setState(() {
      _filteredHistory = _history.where((survey) {
        bool departmentMatch =
            _selectedDepartment == 'Tous' ||
            survey.departmentName == _selectedDepartment;

        bool dateMatch =
            _selectedDate == null ||
            (survey.submittedAt.day == _selectedDate!.day &&
                survey.submittedAt.month == _selectedDate!.month &&
                survey.submittedAt.year == _selectedDate!.year);

        return departmentMatch && dateMatch;
      }).toList();
    });
  }

  Future<void> _showDateFilter() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: AppTheme.backgroundColor,
              onSurface: AppTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _filterHistory();
    }
  }

  Future<void> _deleteSurvey(SurveyHistory survey) async {
    final isEnglish = LocalizationService().isEnglish;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEnglish ? 'Delete Survey' : 'Supprimer le Survey'),
        content: Text(
          isEnglish
              ? 'Are you sure you want to delete this survey?'
              : 'Êtes-vous sûr de vouloir supprimer ce survey?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isEnglish ? 'Cancel' : 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: Text(isEnglish ? 'Delete' : 'Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await HistoryService.deleteSurvey(survey.id);
      _loadHistory();
    }
  }

  Future<void> _shareSurvey(SurveyHistory survey) async {
    try {
      await Share.shareXFiles(
        [XFile(survey.filePath)],
        subject: 'Survey ${survey.departmentName}',
        text:
            'Survey du département ${survey.departmentName} - Novarea Textiles TOGO',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${LocalizationService().isEnglish ? "Error sharing" : "Erreur lors du partage"}: $e',
            ),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _compileAllSurveys() async {
    final isEnglish = LocalizationService().isEnglish;

    if (_filteredHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish ? 'No surveys to compile' : 'Aucun survey à compiler',
          ),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Convertir les SurveyHistory en format attendu par ExcelService
      final allSurveys = _filteredHistory.map((survey) {
        return {
          'department': survey.departmentName,
          'date': survey.submittedAt.toString().split('.')[0],
          'status': 'Complet',
          'questions':
              getQuestionsByDepartment(
                _getDepartmentId(survey.departmentName),
              )[_getDepartmentId(survey.departmentName)] ??
              [],
          'answers': survey.answers,
        };
      }).toList();

      String filePath = await ExcelService.exportAllSurveysToExcel(allSurveys);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish ? 'Compilation completed!' : 'Compilation terminée!',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );

        // Option de partager le fichier compilé
        await Share.shareXFiles(
          [XFile(filePath)],
          subject: isEnglish ? 'Compiled Surveys' : 'Surveys Compilés',
          text: isEnglish
              ? 'Compiled surveys from ${_filteredHistory.length} departments'
              : 'Surveys compilés de ${_filteredHistory.length} départements',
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

  Future<void> _exportUnifiedAudit() async {
    final isEnglish = LocalizationService().isEnglish;

    if (_filteredHistory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish ? 'No audits to export' : 'Aucun audit à exporter',
          ),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, Map<String, String>> allAnswers = {};
      final Map<String, List<Question>> allQuestions = {};
      final Map<String, String> selectedQuestions = {};

      for (final survey in _filteredHistory) {
        final deptId = _getDepartmentId(survey.departmentName);
        if (deptId != null) {
          allQuestions[deptId] = getQuestionsByDepartment(deptId)[deptId] ?? [];
          allAnswers[deptId] = Map<String, String>.from(
            survey.answers.map((key, value) => MapEntry(key, value.toString())),
          );
          if (allQuestions[deptId]!.isNotEmpty) {
            selectedQuestions[deptId] = allQuestions[deptId]!.first.id;
          }
        }
      }

      DateTime auditDate = _filteredHistory.first.submittedAt;

      String filePath = await ExcelService.exportUnifiedAuditToExcel(
        departments,
        allQuestions,
        selectedQuestions,
        allAnswers,
        auditDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish
                  ? 'Unified export completed!'
                  : 'Export unifié terminé!',
            ),
            backgroundColor: AppTheme.successColor,
          ),
        );

        await Share.shareXFiles(
          [XFile(filePath)],
          subject: isEnglish ? 'Unified Audit Export' : 'Export Audit Unifié',
          text: isEnglish
              ? 'Unified audit export from ${_filteredHistory.length} departments'
              : 'Export audit unifié de ${_filteredHistory.length} départements',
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

  Future<void> _showExportOptions() async {
    final isEnglish = LocalizationService().isEnglish;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEnglish ? 'Export Options' : 'Options d\'Export',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.folder_copy,
                  color: AppTheme.primaryColor,
                ),
              ),
              title: Text(isEnglish ? 'Detailed Export' : 'Export Détaillé'),
              subtitle: Text(
                isEnglish
                    ? 'Export all surveys with full details'
                    : 'Exporter tous les surveys avec tous les détails',
              ),
              onTap: () {
                Navigator.pop(context);
                _compileAllSurveys();
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.all_inclusive,
                  color: AppTheme.successColor,
                ),
              ),
              title: Text(isEnglish ? 'Unified Export' : 'Export Unifié'),
              subtitle: Text(
                isEnglish
                    ? 'Export all audits in unified format'
                    : 'Exporter tous les audits en format unifié',
              ),
              onTap: () {
                Navigator.pop(context);
                _exportUnifiedAudit();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getDepartmentId(String departmentName) {
    return departments
        .firstWhere(
          (dept) => dept.name == departmentName,
          orElse: () => departments.first,
        )
        .id;
  }

  Future<void> _clearAllHistory() async {
    final isEnglish = LocalizationService().isEnglish;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEnglish ? 'Clear All History' : 'Effacer tout l\'historique',
        ),
        content: Text(
          isEnglish
              ? 'Are you sure you want to delete all survey history? This action cannot be undone.'
              : 'Êtes-vous sûr de vouloir supprimer tout l\'historique? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isEnglish ? 'Cancel' : 'Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
            child: Text(isEnglish ? 'Clear All' : 'Tout effacer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await HistoryService.clearHistory();
      _loadHistory();
    }
  }

  String _formatDate(DateTime date) {
    final isEnglish = LocalizationService().isEnglish;
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    if (isEnglish) {
      return '$month/$day/$year $hour:$minute';
    }
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = LocalizationService().isEnglish;
    final uniqueDepartments = _history
        .map((h) => h.departmentName)
        .toSet()
        .toList();

    return Scaffold(
      body: Column(
        children: [
          // En-tête
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              20,
              30,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withValues(alpha: 0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                    // Title
                    Text(
                      isEnglish ? 'Survey History' : 'Historique des Surveys',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    // Language toggle button
                    Row(
                      children: [
                        // Clear all button
                        GestureDetector(
                          onTap: _history.isEmpty ? null : _clearAllHistory,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _history.isEmpty
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.delete_sweep,
                              color: _history.isEmpty
                                  ? Colors.white.withValues(alpha: 0.3)
                                  : Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Language toggle
                        GestureDetector(
                          onTap: () => LocalizationService().toggleLanguage(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.language,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  isEnglish ? 'FR' : 'EN',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 2),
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
                  ],
                ),
                const SizedBox(height: 20),

                // Stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatCard(
                      icon: Icons.assignment,
                      value: _filteredHistory.length.toString(),
                      label: isEnglish ? 'Filtered Surveys' : 'Surveys Filtrés',
                    ),
                    _StatCard(
                      icon: Icons.check_circle,
                      value: _filteredHistory
                          .where(
                            (s) => s.submittedAt.isAfter(
                              DateTime.now().subtract(const Duration(days: 7)),
                            ),
                          )
                          .length
                          .toString(),
                      label: isEnglish ? 'This Week' : 'Cette semaine',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filtres
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppTheme.backgroundColor,
            child: Column(
              children: [
                // Filtre par département
                Row(
                  children: [
                    const Icon(
                      Icons.filter_list,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEnglish
                          ? 'Filter by Department:'
                          : 'Filtrer par Département:',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _FilterChip(
                      label: 'Tous',
                      isSelected: _selectedDepartment == 'Tous',
                      onTap: () {
                        setState(() {
                          _selectedDepartment = 'Tous';
                        });
                        _filterHistory();
                      },
                    ),
                    ...uniqueDepartments.map(
                      (dept) => _FilterChip(
                        label: dept,
                        isSelected: _selectedDepartment == dept,
                        onTap: () {
                          setState(() {
                            _selectedDepartment = dept;
                          });
                          _filterHistory();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Filtre par date et compilation
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.dividerColor),
                        ),
                        child: TextButton.icon(
                          onPressed: _showDateFilter,
                          icon: Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                          label: Text(
                            _selectedDate != null
                                ? _formatDate(_selectedDate!)
                                : (isEnglish
                                      ? 'Filter by Date'
                                      : 'Filtrer par Date'),
                            style: TextStyle(
                              fontSize: 12,
                              color: _selectedDate != null
                                  ? AppTheme.primaryColor
                                  : AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: AppTheme.primaryGradient,
                      ),
                      child: TextButton.icon(
                        onPressed: _filteredHistory.isEmpty
                            ? null
                            : _showExportOptions,
                        icon: const Icon(
                          Icons.file_download,
                          size: 16,
                          color: Colors.white,
                        ),
                        label: Text(
                          isEnglish ? 'Export' : 'Exporter',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Liste de l'historique
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredHistory.isEmpty
                ? _EmptyState(
                    isEnglish: isEnglish,
                    hasFilters:
                        _selectedDepartment != 'Tous' || _selectedDate != null,
                  )
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredHistory.length,
                      itemBuilder: (context, index) {
                        final survey = _filteredHistory[index];
                        return _HistoryCard(
                          survey: survey,
                          isEnglish: isEnglish,
                          formattedDate: _formatDate(survey.submittedAt),
                          onShare: () => _shareSurvey(survey),
                          onDelete: () => _deleteSurvey(survey),
                          index: index,
                        );
                      },
                    ),
                  ),
          ),

          const AppFooter(),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          border: Border.all(color: AppTheme.dividerColor),
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isEnglish;
  final bool hasFilters;

  const _EmptyState({required this.isEnglish, required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history,
              size: 50,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            hasFilters
                ? (isEnglish
                      ? 'No surveys found with current filters'
                      : 'Aucun survey trouvé avec les filtres actuels')
                : (isEnglish ? 'No History Yet' : 'Pas encore d\'historique'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? (isEnglish
                      ? 'Try removing some filters to see more results'
                      : 'Essayez de retirer certains filtres pour voir plus de résultats')
                : (isEnglish
                      ? 'Your submitted surveys will appear here'
                      : 'Vos surveys soumis apparaîtront ici'),
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
          if (hasFilters) ...[
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: AppTheme.primaryGradient,
              ),
              child: TextButton(
                onPressed: () {
                  // Réinitialiser les filtres
                  // Cette logique devra être implémentée dans le state parent
                },
                child: Text(
                  isEnglish ? 'Clear Filters' : 'Effacer les Filtres',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _HistoryCard extends StatelessWidget {
  final SurveyHistory survey;
  final bool isEnglish;
  final String formattedDate;
  final VoidCallback onShare;
  final VoidCallback onDelete;
  final int index;

  const _HistoryCard({
    required this.survey,
    required this.isEnglish,
    required this.formattedDate,
    required this.onShare,
    required this.onDelete,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.assignment_turned_in,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            survey.departmentName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 12,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(
                                Icons.question_answer,
                                size: 12,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${survey.questionsCount} ${isEnglish ? "questions" : "questions"}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Actions
                    Row(
                      children: [
                        IconButton(
                          onPressed: onShare,
                          icon: const Icon(
                            Icons.share,
                            color: AppTheme.primaryColor,
                          ),
                          tooltip: isEnglish ? 'Share' : 'Partager',
                        ),
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppTheme.errorColor,
                          ),
                          tooltip: isEnglish ? 'Delete' : 'Supprimer',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 80).ms)
        .slideX(begin: 0.1, end: 0);
  }
}

//code by manuel
