class QuestionnaireModel {
  final String id;
  final String title;
  final String description;

  const QuestionnaireModel({
    required this.id,
    required this.title,
    required this.description,
  });

  factory QuestionnaireModel.fromJson(Map<String, dynamic> json) {
    return QuestionnaireModel(
      id: json['questionnaireId']?.toString() ??
          json['id']?.toString() ??
          '',
      title: json['question']?.toString() ??
          json['title']?.toString() ??
          json['name']?.toString() ??
          '',
      description: json['type']?.toString() ??
          json['description']?.toString() ??
          json['shortDescription']?.toString() ??
          '',
    );
  }
}
