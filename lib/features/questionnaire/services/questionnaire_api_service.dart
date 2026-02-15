import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../models/question_model.dart';
import '../models/questionnaire_model.dart';
import '../models/submission_model.dart';
import 'submission_api_service.dart';

class QuestionnaireApiService {
  Future<List<QuestionnaireModel>> getQuestionnaires() async {
    final response = await http.get(Uri.parse(ApiConstants.questionnaires));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List data = jsonDecode(response.body);
      return data.map((e) => QuestionnaireModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load questionnaires');
    }
  }

  /// Fetches exactly 5 MCQ questions for a questionnaire (from /questionnaires filtered by questionnaireId).
  /// Returns at most 5 questions; if API returns fewer, the list will have fewer (controller shows error).
  Future<List<QuestionModel>> getQuestions(String questionnaireId) async {
    final response = await http.get(Uri.parse(ApiConstants.questionnaires));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List data = jsonDecode(response.body);
      final filtered = data
          .where(
            (e) =>
                e['questionnaireId']?.toString() == questionnaireId.toString(),
          )
          .toList();

      final list = filtered.asMap().entries.map((entry) {
        final json = Map<String, dynamic>.from(entry.value as Map);
        json['id'] ??= '${questionnaireId}_${entry.key}';
        return QuestionModel.fromJson(json);
      }).toList();

      return list.take(5).toList();
    } else {
      throw Exception('Failed to load questions');
    }
  }

  /// Optional sync: send submission to Mock API. Does not throw.
  Future<void> submitAnswers(SubmissionModel submission) async {
    await SubmissionApiService.syncSubmission(submission);
  }
}
