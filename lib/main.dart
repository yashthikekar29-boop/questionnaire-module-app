import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/services/local_submission_service.dart';
import 'core/services/storage_service.dart';
import 'data/local/submission_model_adapter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local storage: Hive (session + submissions persist across restart and logout/login)
  await StorageService.init();
  Hive.registerAdapter(SubmissionModelAdapter());

  final storageService = StorageService();
  await storageService.openBoxes();
  Get.put(storageService, permanent: true);

  final localSubmissionService = LocalSubmissionService();
  await localSubmissionService.openBox();
  Get.put(localSubmissionService, permanent: true);

  runApp(const QuestionnaireApp());
}

class QuestionnaireApp extends StatelessWidget {
  const QuestionnaireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Questionnaire App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      initialRoute: _resolveInitialRoute(),
      getPages: AppPages.pages,
    );
  }

  /// If user is already logged in, go straight to Home
  String _resolveInitialRoute() {
    final storageService = Get.find<StorageService>();
    return storageService.isLoggedIn ? AppRoutes.home : AppRoutes.login;
  }
}
