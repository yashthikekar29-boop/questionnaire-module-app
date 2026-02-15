/// Model for a questionnaire submission stored offline.
/// Hive is primary; API sync is optional. isSynced tracks sync status.
class SubmissionModel {
  final String id;
  final String questionnaireId;
  final String questionnaireName;
  final Map<String, String> answers;
  final String submissionDateTime;
  final double? latitude;
  final double? longitude;
  final bool isSynced;

  const SubmissionModel({
    required this.id,
    required this.questionnaireId,
    required this.questionnaireName,
    required this.answers,
    required this.submissionDateTime,
    this.latitude,
    this.longitude,
    this.isSynced = false,
  });

  SubmissionModel copyWith({
    String? id,
    String? questionnaireId,
    String? questionnaireName,
    Map<String, String>? answers,
    String? submissionDateTime,
    double? latitude,
    double? longitude,
    bool? isSynced,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      questionnaireId: questionnaireId ?? this.questionnaireId,
      questionnaireName: questionnaireName ?? this.questionnaireName,
      answers: answers ?? Map<String, String>.from(this.answers),
      submissionDateTime: submissionDateTime ?? this.submissionDateTime,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    final answersRaw = json['answers'] ?? json['selectedAnswers'];
    final Map<String, String> parsedAnswers = {};
    if (answersRaw is Map) {
      for (final e in answersRaw.entries) {
        parsedAnswers[e.key.toString()] = e.value.toString();
      }
    }
    return SubmissionModel(
      id: json['id']?.toString() ?? '',
      questionnaireId: json['questionnaireId']?.toString() ?? '',
      questionnaireName: json['questionnaireName']?.toString() ?? '',
      answers: parsedAnswers,
      submissionDateTime:
          json['submissionDateTime']?.toString() ?? json['dateTime']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isSynced: json['isSynced'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'questionnaireId': questionnaireId,
        'questionnaireName': questionnaireName,
        'answers': answers,
        'submissionDateTime': submissionDateTime,
        'latitude': latitude,
        'longitude': longitude,
        'isSynced': isSynced,
      };

  /// JSON for Mock API sync: omits null and isSynced to avoid 400.
  Map<String, dynamic> toJsonForApi() {
    final map = <String, dynamic>{
      'id': id,
      'questionnaireId': questionnaireId,
      'questionnaireName': questionnaireName,
      'selectedAnswers': answers,
      'dateTime': submissionDateTime,
    };
    if (latitude != null) map['latitude'] = latitude;
    if (longitude != null) map['longitude'] = longitude;
    return map;
  }
}
