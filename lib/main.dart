
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/app.dart';
import 'app/bindings/initial_binding.dart';

Future<void> main() async {
  // Initialize Flutter.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before using Firebase services.
  await Firebase.initializeApp();

  // Load saved user preferences.
  final preferences = await SharedPreferences.getInstance();

  // Register SharedPreferences in GetX.
  Get.put<SharedPreferences>(preferences);

  // Initialize application dependencies.
  InitialBinding().dependencies();

  // Start Vibely.
  runApp(const VibelyApp());
}
