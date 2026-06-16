import 'package:flame/flame.dart' show Flame;
import 'package:flutter/material.dart' show WidgetsFlutterBinding, runApp;

import 'package:quiz_crash/core/app.dart' show QuizCrashApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set the prefix so Sprite.load('file.png') resolves to
  // assets/images/file.png (the actual Flutter asset key).
  Flame.images.prefix = 'assets/images/';

  runApp(const QuizCrashApp());
}
