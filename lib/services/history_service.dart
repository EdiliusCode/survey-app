import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/survey_history.dart';

class HistoryService {
  static const String _fileName = 'survey_history.json';
  
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }
  
  static Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/$_fileName');
  }
  
  // Sauvegarder un survey dans l'historique
  static Future<void> saveSurvey(SurveyHistory survey) async {
    try {
      final history = await getSurveyHistory();
      history.insert(0, survey); // Ajouter au début (plus récent en premier)
      
      final file = await _localFile;
      final jsonList = history.map((s) => s.toJson()).toList();
      await file.writeAsString(jsonEncode(jsonList));
    } catch (e) {
      // Si erreur, créer un nouveau fichier
      final file = await _localFile;
      final survey = [survey];
      await file.writeAsString(jsonEncode(survey.map((s) => s.toJson()).toList()));
    }
  }
  
  // Récupérer tout l'historique
  static Future<List<SurveyHistory>> getSurveyHistory() async {
    try {
      final file = await _localFile;
      if (!await file.exists()) {
        return [];
      }
      
      final contents = await file.readAsString();
      if (contents.isEmpty) {
        return [];
      }
      
      final List<dynamic> jsonList = jsonDecode(contents);
      return jsonList.map((json) => SurveyHistory.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }
  
  // Supprimer un survey de l'historique
  static Future<void> deleteSurvey(String id) async {
    final history = await getSurveyHistory();
    history.removeWhere((survey) => survey.id == id);
    
    final file = await _localFile;
    final jsonList = history.map((s) => s.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }
  
  // Effacer tout l'historique
  static Future<void> clearHistory() async {
    final file = await _localFile;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
