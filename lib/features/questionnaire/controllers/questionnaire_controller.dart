import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/services/local_submission_service.dart';
import '../models/question_model.dart';
import '../models/questionnaire_model.dart';
import '../models/submission_model.dart';
import '../services/questionnaire_api_service.dart';

class QuestionnaireController extends GetxController {
  static const int requiredQuestionCount = 5;

  final QuestionnaireApiService _apiService = QuestionnaireApiService();
  final LocalSubmissionService _localSubmissionService =
      Get.find<LocalSubmissionService>();

  final RxList<QuestionModel> questions = <QuestionModel>[].obs;
  final RxMap<String, int> selectedAnswers = <String, int>{}.obs;
  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxSet<String> unansweredIds = <String>{}.obs;

  double? latitude;
  double? longitude;

  late final QuestionnaireModel questionnaire;

  @override
  void onInit() {
    super.onInit();
    questionnaire = Get.arguments as QuestionnaireModel;
    _getCurrentLocation();
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await _apiService.getQuestions(questionnaire.id);
      questions.value = list;
      if (list.length != requiredQuestionCount) {
        errorMessage.value =
            'This questionnaire must have exactly $requiredQuestionCount questions (found ${list.length}).';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load questions. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      latitude = pos.latitude;
      longitude = pos.longitude;
    } catch (_) {
      // Location optional; ignore
    }
  }

  void selectAnswer(String questionId, int index) {
    selectedAnswers[questionId] = index;
    selectedAnswers.refresh();
    unansweredIds.remove(questionId);
  }

  int? getSelectedIndex(String questionId) => selectedAnswers[questionId];

  bool get allQuestionsAnswered =>
      questions.isNotEmpty && selectedAnswers.length == questions.length;

  bool get hasExactlyFiveQuestions => questions.length == requiredQuestionCount;

  /// Offline-first submit: validate all 5 answered → save to Hive → success snackbar → navigate.
  /// Optional API sync in background; on failure only log and keep isSynced = false.
  Future<void> submit() async {
    if (!hasExactlyFiveQuestions) {
      Get.snackbar(
        'Cannot submit',
        'This questionnaire must have exactly $requiredQuestionCount questions.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    if (!allQuestionsAnswered) {
      final unanswered = questions
          .where((q) => !selectedAnswers.containsKey(q.id))
          .toList();
      unansweredIds.assignAll(unanswered.map((q) => q.id));
      Get.snackbar(
        'Answer all questions',
        'Please answer all $requiredQuestionCount questions before submitting.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(Get.context!).colorScheme.error,
        colorText: Colors.white,
      );
      errorMessage.value = 'Please answer all questions before submitting.';
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final Map<String, String> selectedAnswersMap = {};
      for (final q in questions) {
        final idx = selectedAnswers[q.id];
        if (idx != null) selectedAnswersMap[q.id] = q.options[idx];
      }

      final submission = SubmissionModel(
        id: const Uuid().v4(),
        questionnaireId: questionnaire.id,
        questionnaireName: questionnaire.title,
        answers: selectedAnswersMap,
        submissionDateTime: DateTime.now().toIso8601String(),
        latitude: latitude,
        longitude: longitude,
        isSynced: false,
      );

      await _localSubmissionService.saveSubmission(submission);
      _localSubmissionService.printAllSubmissions();

      Get.snackbar(
        'Submitted!',
        'Your answers have been saved successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      await Future.delayed(const Duration(milliseconds: 400));
      Get.offAllNamed(AppRoutes.home);

      _syncInBackground(submission);
    } catch (e) {
      Get.snackbar(
        'Submission failed',
        'Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Theme.of(Get.context!).colorScheme.error,
        colorText: Colors.white,
      );
      errorMessage.value = 'Submission failed. Please try again.';
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Optional API sync. On success set isSynced = true; on failure only log.
  Future<void> _syncInBackground(SubmissionModel submission) async {
    try {
      await _apiService.submitAnswers(submission);
      await _localSubmissionService.updateSubmissionSyncStatus(
        submission.id,
        true,
      );
    } catch (e) {
      debugPrint('Submission sync failed (optional): $e');
    }
  }
}
