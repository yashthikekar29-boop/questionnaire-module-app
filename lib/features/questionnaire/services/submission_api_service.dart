import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../models/submission_model.dart';

/// Optional Mock API sync for submissions.
/// Throws on failure so caller can set isSynced = false and log; does not block user.
class SubmissionApiService {
  /// POST submission to Mock API. Throws on non-2xx or network error.
  static Future<void> syncSubmission(SubmissionModel submission) async {
    final url = Uri.parse(ApiConstants.submissions);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(submission.toJsonForApi()),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Sync failed: ${response.statusCode}');
    }
  }
}
