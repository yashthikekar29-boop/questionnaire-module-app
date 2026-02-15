import 'package:get/get.dart';

import '../../questionnaire/models/questionnaire_model.dart';
import '../../questionnaire/services/questionnaire_api_service.dart';

class HomeController extends GetxController {
  final QuestionnaireApiService _apiService = QuestionnaireApiService();

  final RxList<QuestionnaireModel> questionnaires = <QuestionnaireModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchQuestionnaires();
  }

  Future<void> fetchQuestionnaires() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final list = await _apiService.getQuestionnaires();
      questionnaires.value = list;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async {
    await fetchQuestionnaires();
  }
}
