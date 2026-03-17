class SurveyHistory {
  final String id;
  final String departmentName;
  final DateTime submittedAt;
  final int questionsCount;
  final String filePath;
  final Map<String, dynamic> answers;
  final String auditDate;

  SurveyHistory({
    required this.id,
    required this.departmentName,
    required this.submittedAt,
    required this.questionsCount,
    required this.filePath,
    required this.answers,
    required this.auditDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departmentName': departmentName,
      'submittedAt': submittedAt.toIso8601String(),
      'questionsCount': questionsCount,
      'filePath': filePath,
      'answers': answers,
      'auditDate': auditDate,
    };
  }

  factory SurveyHistory.fromJson(Map<String, dynamic> json) {
    return SurveyHistory(
      id: json['id'] as String,
      departmentName: json['departmentName'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      questionsCount: json['questionsCount'] as int,
      filePath: json['filePath'] as String,
      answers: json['answers'] as Map<String, dynamic>,
      auditDate: json['auditDate'] as String,
    );
  }
}
