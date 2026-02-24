class SurveyHistory {
  final String id;
  final String departmentName;
  final DateTime submittedAt;
  final int questionsCount;
  final String filePath;

  SurveyHistory({
    required this.id,
    required this.departmentName,
    required this.submittedAt,
    required this.questionsCount,
    required this.filePath,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departmentName': departmentName,
      'submittedAt': submittedAt.toIso8601String(),
      'questionsCount': questionsCount,
      'filePath': filePath,
    };
  }

  factory SurveyHistory.fromJson(Map<String, dynamic> json) {
    return SurveyHistory(
      id: json['id'] as String,
      departmentName: json['departmentName'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      questionsCount: json['questionsCount'] as int,
      filePath: json['filePath'] as String,
    );
  }
}
