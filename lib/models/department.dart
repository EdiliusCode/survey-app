import '../services/localization_service.dart';

class Department {
  final String id;
  final String nameFr;
  final String nameEn;
  final String icon;
  final String descriptionFr;
  final String descriptionEn;

  const Department({
    required this.id,
    required this.nameFr,
    required this.nameEn,
    required this.icon,
    required this.descriptionFr,
    required this.descriptionEn,
  });

  String get name => LocalizationService().isEnglish ? nameEn : nameFr;
  String get description => LocalizationService().isEnglish ? descriptionEn : descriptionFr;
}

class Question {
  final String id;
  final String textFr;
  final String textEn;
  final QuestionType type;
  final List<String>? predefinedAnswersFr;
  final List<String>? predefinedAnswersEn;
  bool isRequired;
  final String? checkType;
  final String? auditHeader;

  Question({
    required this.id,
    required this.textFr,
    required this.textEn,
    required this.type,
    this.predefinedAnswersFr,
    this.predefinedAnswersEn,
    this.isRequired = true,
    this.checkType,
    this.auditHeader,
  });

  String get text => LocalizationService().isEnglish ? textEn : textFr;
  List<String>? get predefinedAnswers => 
      LocalizationService().isEnglish ? predefinedAnswersEn : predefinedAnswersFr;
}

enum QuestionType {
  singleChoice,
  multipleChoice,
  text,
  rating,
  yesNo,
}

class SurveyResponse {
  final String departmentId;
  final String departmentName;
  final Map<String, dynamic> answers;
  final DateTime submittedAt;

  SurveyResponse({
    required this.departmentId,
    required this.departmentName,
    required this.answers,
    required this.submittedAt,
  });
}
