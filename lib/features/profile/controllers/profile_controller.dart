import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/local_submission_service.dart';
import '../../../core/services/storage_service.dart';
import '../../questionnaire/models/submission_model.dart';

/// Profile data comes ONLY from Hive (session for email, submissions box for count and history).
class ProfileController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final LocalSubmissionService _localSubmissionService =
      Get.find<LocalSubmissionService>();

  final RxList<SubmissionModel> submissions = <SubmissionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadSubmissions();
  }

  void _loadSubmissions() {
    submissions.value = _localSubmissionService.getAllSubmissions();
  }

  void refreshSubmissions() {
    _loadSubmissions();
  }

  String get userEmail => _storageService.userEmail ?? 'Unknown';

  int get totalSubmissions => _localSubmissionService.getSubmissionCount();

  Future<void> logout() async {
    await _storageService.clearUserSession();
    Get.offAllNamed(AppRoutes.login);
  }
}
