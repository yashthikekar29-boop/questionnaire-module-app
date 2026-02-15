import 'dart:convert';

import 'package:hive/hive.dart';

import '../../features/questionnaire/models/submission_model.dart';

/// Hive TypeAdapter for SubmissionModel.
/// Enables Box of SubmissionModel for offline-first submissions.
class SubmissionModelAdapter extends TypeAdapter<SubmissionModel> {
  @override
  int get typeId => 0;

  @override
  SubmissionModel read(BinaryReader reader) {
    final id = reader.readString();
    final questionnaireId = reader.readString();
    final questionnaireName = reader.readString();
    final answersJson = reader.readString();
    final Map<String, String> answers = {};
    try {
      final decoded = jsonDecode(answersJson) as Map<String, dynamic>?;
      if (decoded != null) {
        for (final e in decoded.entries) {
          answers[e.key.toString()] = e.value.toString();
        }
      }
    } catch (_) {}
    final submissionDateTime = reader.readString();
    final hasLat = reader.readBool();
    final latitude = hasLat ? reader.readDouble() : null;
    final hasLng = reader.readBool();
    final longitude = hasLng ? reader.readDouble() : null;
    final isSynced = reader.readBool();

    return SubmissionModel(
      id: id,
      questionnaireId: questionnaireId,
      questionnaireName: questionnaireName,
      answers: answers,
      submissionDateTime: submissionDateTime,
      latitude: latitude,
      longitude: longitude,
      isSynced: isSynced,
    );
  }

  @override
  void write(BinaryWriter writer, SubmissionModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.questionnaireId);
    writer.writeString(obj.questionnaireName);
    writer.writeString(jsonEncode(obj.answers));
    writer.writeString(obj.submissionDateTime);
    writer.writeBool(obj.latitude != null);
    if (obj.latitude != null) writer.writeDouble(obj.latitude!);
    writer.writeBool(obj.longitude != null);
    if (obj.longitude != null) writer.writeDouble(obj.longitude!);
    writer.writeBool(obj.isSynced);
  }
}
