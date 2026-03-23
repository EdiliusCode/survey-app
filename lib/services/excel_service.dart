import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../models/department.dart';
import '../models/survey_history.dart';

class ExcelService {
  static Future<String> exportSurveyToExcel(
    String departmentName,
    List<Question> questions,
    Map<String, dynamic> answers,
  ) async {
    var excel = Excel.createExcel();

    String sheetName = departmentName.length > 20
        ? departmentName.substring(0, 20)
        : departmentName;
    var sheet = excel[sheetName];
    excel.delete('Sheet1');

    // En-tête avec le nom de l'entreprise
    sheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Département: $departmentName'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    // En-têtes
    sheet.appendRow([
      TextCellValue('Département'),
      TextCellValue('Question'),
      TextCellValue('Type'),
      TextCellValue('Réponse'),
    ]);

    // Ajouter les données
    for (var question in questions) {
      String answer = answers[question.id]?.toString() ?? 'Non répondu';
      String questionType = question.checkType ?? 'N/A';
      sheet.appendRow([
        TextCellValue(departmentName),
        TextCellValue(question.text),
        TextCellValue(questionType),
        TextCellValue(answer),
      ]);
    }

    // Ajouter la date de soumission
    sheet.appendRow([]);
    sheet.appendRow([
      TextCellValue('Date de soumission'),
      TextCellValue(DateTime.now().toString().split('.')[0]),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    // Sauvegarder le fichier
    Directory? directory = await getApplicationDocumentsDirectory();
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String fileName = 'Survey_${departmentName}_$timestamp.xlsx';
    String filePath = '${directory.path}/$fileName';

    var file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    return filePath;
  }

  static Future<String> exportAllSurveysToExcel(
    List<Map<String, dynamic>> allSurveys,
  ) async {
    var excel = Excel.createExcel();

    var summarySheet = excel['Résumé'];
    excel.delete('Sheet1');

    summarySheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    summarySheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    summarySheet.appendRow([
      TextCellValue('Département'),
      TextCellValue('Date'),
      TextCellValue('Statut'),
      TextCellValue('Questions Répondues'),
    ]);

    for (var survey in allSurveys) {
      int answeredQuestions = 0;
      if (survey['answers'] != null) {
        answeredQuestions = survey['answers'].values
            .where((answer) => answer != null && answer.toString().isNotEmpty)
            .length;
      }

      summarySheet.appendRow([
        TextCellValue(survey['department'] ?? ''),
        TextCellValue(survey['date'] ?? ''),
        TextCellValue(survey['status'] ?? 'Complet'),
        TextCellValue(answeredQuestions.toString()),
      ]);
    }

    // Créer une feuille pour chaque département
    for (var survey in allSurveys) {
      String deptName = survey['department'] ?? 'Unknown';
      List<Question> questions = survey['questions'] ?? [];
      Map<String, dynamic> answers = survey['answers'] ?? {};

      String sheetName = deptName.length > 20
          ? deptName.substring(0, 20)
          : deptName;
      var sheet = excel[sheetName];

      // En-tête avec le nom de l'entreprise
      sheet.appendRow([
        TextCellValue('NOVAREA TEXTILES TOGO'),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue('Département: $deptName'),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
      ]);

      sheet.appendRow([
        TextCellValue('Département'),
        TextCellValue('Question'),
        TextCellValue('Type'),
        TextCellValue('Réponse'),
      ]);

      for (var question in questions) {
        String answer = answers[question.id]?.toString() ?? 'Non répondu';
        String questionType = question.checkType ?? 'N/A';
        sheet.appendRow([
          TextCellValue(deptName),
          TextCellValue(question.text),
          TextCellValue(questionType),
          TextCellValue(answer),
        ]);
      }

      sheet.appendRow([]);
      sheet.appendRow([
        TextCellValue('Date de soumission'),
        TextCellValue(survey['date'] ?? ''),
        TextCellValue(''),
        TextCellValue(''),
      ]);
    }

    // Créer une feuille consolidée
    var consolidatedSheet = excel['Consolidé'];

    consolidatedSheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    consolidatedSheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    consolidatedSheet.appendRow([
      TextCellValue('Département'),
      TextCellValue('Question'),
      TextCellValue('Type'),
      TextCellValue('Réponse'),
    ]);

    for (var survey in allSurveys) {
      String deptName = survey['department'] ?? 'Unknown';
      List<Question> questions = survey['questions'] ?? [];
      Map<String, dynamic> answers = survey['answers'] ?? {};

      for (var question in questions) {
        String answer = answers[question.id]?.toString() ?? 'Non répondu';
        String questionType = question.checkType ?? 'N/A';
        consolidatedSheet.appendRow([
          TextCellValue(deptName),
          TextCellValue(question.text),
          TextCellValue(questionType),
          TextCellValue(answer),
        ]);
      }
    }

    // Sauvegarder
    Directory? directory = await getApplicationDocumentsDirectory();
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String fileName = 'AllSurveys_$timestamp.xlsx';
    String filePath = '${directory.path}/$fileName';

    var file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    return filePath;
  }

  // Nouvelle méthode pour exporter un seul survey avec plus de détails
  static Future<String> exportSingleSurveyWithDetails(
    SurveyHistory survey,
    List<Question> questions,
  ) async {
    var excel = Excel.createExcel();

    String sheetName = survey.departmentName.length > 20
        ? survey.departmentName.substring(0, 20)
        : survey.departmentName;
    var sheet = excel[sheetName];
    excel.delete('Sheet1');

    // En-tête
    sheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Audit Date: ${survey.auditDate}'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Department: ${survey.departmentName}'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    // En-têtes
    sheet.appendRow([
      TextCellValue('Department'),
      TextCellValue('Question'),
      TextCellValue('Type'),
      TextCellValue('Response'),
    ]);

    // Données
    for (var question in questions) {
      String answer = survey.answers[question.id]?.toString() ?? 'Not Answered';
      String questionType = question.checkType ?? 'N/A';
      sheet.appendRow([
        TextCellValue(survey.departmentName),
        TextCellValue(question.text),
        TextCellValue(questionType),
        TextCellValue(answer),
      ]);
    }

    // Informations de soumission
    sheet.appendRow([]);
    sheet.appendRow([
      TextCellValue('Submission Date'),
      TextCellValue(survey.submittedAt.toString().split('.')[0]),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Total Questions'),
      TextCellValue(questions.length.toString()),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Answered Questions'),
      TextCellValue(survey.answers.length.toString()),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    // Sauvegarder
    Directory? directory = await getApplicationDocumentsDirectory();
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String fileName =
        'Survey_${survey.departmentName}_${survey.auditDate}_$timestamp.xlsx';
    String filePath = '${directory.path}/$fileName';

    var file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    return filePath;
  }

  static Future<String> exportUnifiedAuditToExcel(
    List<Department> departments,
    Map<String, List<Question>> departmentQuestions,
    Map<String, String> selectedQuestions,
    Map<String, Map<String, String>> answers,
    DateTime auditDate,
  ) async {
    var excel = Excel.createExcel();

    var sheet = excel['Unified Audit'];
    excel.delete('Sheet1');

    sheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Unified Audit - All Departments'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Audit Date: ${auditDate.toString().split(' ')[0]}'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    sheet.appendRow([
      TextCellValue('Department'),
      TextCellValue('Audit Header'),
      TextCellValue('Question'),
      TextCellValue('Type'),
      TextCellValue('Response'),
      TextCellValue('Audit Date'),
    ]);

    for (var dept in departments) {
      final questions = departmentQuestions[dept.id] ?? [];
      final selectedQId = selectedQuestions[dept.id];

      Question? question;
      if (selectedQId != null) {
        question = questions.firstWhere(
          (q) => q.id == selectedQId,
          orElse: () => questions.first,
        );
      } else if (questions.isNotEmpty) {
        question = questions.first;
      }

      if (question != null) {
        final deptAnswers = answers[dept.id] ?? {};
        final answer = deptAnswers[question.id] ?? 'Not Answered';
        sheet.appendRow([
          TextCellValue(dept.name),
          TextCellValue(question.auditHeader ?? 'N/A'),
          TextCellValue(question.text),
          TextCellValue(question.checkType ?? 'N/A'),
          TextCellValue(answer),
          TextCellValue(auditDate.toString().split(' ')[0]),
        ]);
      }
    }

    sheet.appendRow([]);
    sheet.appendRow([
      TextCellValue('Submission Date'),
      TextCellValue(DateTime.now().toString().split('.')[0]),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Total Departments'),
      TextCellValue(departments.length.toString()),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Departments Audited'),
      TextCellValue(answers.length.toString()),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    Directory? directory = await getApplicationDocumentsDirectory();
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    String fileName =
        'UnifiedAudit_${auditDate.toString().split(' ')[0]}_$timestamp.xlsx';
    String filePath = '${directory.path}/$fileName';

    var file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    return filePath;
  }
}
