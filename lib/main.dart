
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/bindings/initial_binding.dart';

Future<void> main() async {
  // Initialize Flutter before loading services.
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved user preferences.
  final preferences = await SharedPreferences.getInstance();

  // Register SharedPreferences in GetX.
  Get.put<SharedPreferences>(preferences);

  // Initialize application dependencies.
  InitialBinding().dependencies();

  // Start Vibely.
  runApp(const VibelyApp());
}
