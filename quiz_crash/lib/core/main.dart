import 'package:flutter/material.dart' show WidgetsFlutterBinding, runApp;

import 'package:quiz_crash/core/app.dart' show QuizCrashApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QuizCrashApp());
}
