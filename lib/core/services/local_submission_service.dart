import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/questionnaire/models/submission_model.dart';

/// Local Storage Service (Hive) for questionnaire submissions.
/// - All submitted questionnaires are saved here (mandatory offline storage).
/// - Data persists after app restart and after logout/login.
/// - Used for submission history and total count on Profile (offline only).
class LocalSubmissionService {
  static const String submissionsBoxName = 'submissions';

  late Box<SubmissionModel> _box;

  /// Open the Hive submissions box. Call after Hive.initFlutter() and adapter registration.
  Future<void> openBox() async {
    _box = await Hive.openBox<SubmissionModel>(submissionsBoxName);
  }

  /// Save submission to Hive. Key = submission.id.
  Future<void> saveSubmission(SubmissionModel submission) async {
    await _box.put(submission.id, submission);
  }

  /// All submissions, newest first.
  List<SubmissionModel> getAllSubmissions() {
    final list = _box.values.toList();
    list.sort((a, b) =>
        b.submissionDateTime.compareTo(a.submissionDateTime));
    return list;
  }

  /// Total number of submissions.
  int getSubmissionCount() => _box.length;

  /// Update sync status after optional API sync.
  Future<void> updateSubmissionSyncStatus(String id, bool isSynced) async {
    final submission = _box.get(id);
    if (submission == null) return;
    await _box.put(
      id,
      submission.copyWith(isSynced: isSynced),
    );
  }

  /// Debug: fetch all Hive values and print to console. Call after submit for verification.
  void printAllSubmissions() {
    final all = getAllSubmissions();
    debugPrint('─── Hive submissions (box: $submissionsBoxName, count: ${all.length}) ───');
    for (final s in all) {
      debugPrint(
        '  id: ${s.id}, questionnaire: ${s.questionnaireName}, '
        'dateTime: ${s.submissionDateTime}, isSynced: ${s.isSynced}, '
        'answers: ${s.answers.length}',
      );
    }
    debugPrint('────────────────────────────────────────────────────────────');
  }
}
