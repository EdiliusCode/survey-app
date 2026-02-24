import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../models/department.dart';

class ExcelService {
  static Future<String> exportSurveyToExcel(
    String departmentName,
    List<Question> questions,
    Map<String, dynamic> answers,
  ) async {
    var excel = Excel.createExcel();
    
    // Supprimer la feuille par défaut
    excel.delete('Sheet1');
    
    // Créer une nouvelle feuille avec le nom du département
    String sheetName = departmentName.length > 20 
        ? departmentName.substring(0, 20) 
        : departmentName;
    var sheet = excel[sheetName];
    
    // En-tête avec le nom de l'entreprise
    sheet.appendRow([
      TextCellValue('NOVAREA TEXTILES TOGO'),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Département: $departmentName'),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue(''),
    ]);
    
    // En-têtes
    sheet.appendRow([
      TextCellValue('Question'),
      TextCellValue('Réponse'),
    ]);
    
    // Ajouter les données
    for (var question in questions) {
      String answer = answers[question.id]?.toString() ?? 'Non répondu';
      sheet.appendRow([
        TextCellValue(question.text),
        TextCellValue(answer),
      ]);
    }
    
    // Ajouter la date de soumission
    sheet.appendRow([]);
    sheet.appendRow([
      TextCellValue('Date de soumission'),
      TextCellValue(DateTime.now().toString().split('.')[0]),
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
    excel.delete('Sheet1');
    
    // Créer une feuille de résumé
    var summarySheet = excel['Résumé'];
    
    summarySheet.appendRow([
      TextCellValue('Département'),
      TextCellValue('Date'),
      TextCellValue('Statut'),
    ]);
    
    for (var survey in allSurveys) {
      summarySheet.appendRow([
        TextCellValue(survey['department'] ?? ''),
        TextCellValue(survey['date'] ?? ''),
        TextCellValue(survey['status'] ?? 'Complet'),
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
      ]);
      sheet.appendRow([
        TextCellValue('Département: $deptName'),
        TextCellValue(''),
      ]);
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue(''),
      ]);
      
      sheet.appendRow([
        TextCellValue('Question'),
        TextCellValue('Réponse'),
      ]);
      
      for (var question in questions) {
        String answer = answers[question.id]?.toString() ?? 'Non répondu';
        sheet.appendRow([
          TextCellValue(question.text),
          TextCellValue(answer),
        ]);
      }
      
      sheet.appendRow([]);
      sheet.appendRow([
        TextCellValue('Date de soumission'),
        TextCellValue(survey['date'] ?? ''),
      ]);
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
}
