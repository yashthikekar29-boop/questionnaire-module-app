import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Questionnaires'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => Get.toNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.errorMessage.value.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonal(
                      onPressed: controller.fetchQuestionnaires,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (controller.questionnaires.isEmpty) {
              return const Center(child: Text('No questionnaires found'));
            }

            return RefreshIndicator(
              onRefresh: controller.onRefresh,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.questionnaires.length,
                itemBuilder: (context, index) {
                  final q = controller.questionnaires[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        q.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(q.description),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Get.toNamed(AppRoutes.questionnaire, arguments: q);
                      },
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }
}
