/// Hive box names for offline storage.
class StorageConstants {
  StorageConstants._();

  // Session storage - stores logged-in user
  static const String sessionBox = 'session_box';
  static const String userKey = 'user';

  // Submission storage - stores questionnaire responses
  static const String submissionsBox = 'submissions_box';
}
