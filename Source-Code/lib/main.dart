import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/antora_controller.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final controller = AntoraController(storage: storage);
  await controller.load();
  runApp(AntoraApp(controller: controller));
}
