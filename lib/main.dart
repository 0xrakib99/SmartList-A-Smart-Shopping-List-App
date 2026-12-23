import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/smart_list_app.dart';
import 'controllers/smart_list_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final controller = SmartListController();
  await controller.init();
  Get.put(controller, permanent: true);
  runApp(const SmartListApp());
}
