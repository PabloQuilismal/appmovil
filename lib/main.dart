import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/student/home_student_screen.dart';
import 'screens/student/chat_screen.dart';
import 'screens/parent/home_parent_screen.dart';
import 'screens/student/profile_student_screen.dart';
import 'screens/parent/link_student_screen.dart';
import 'services/notification_service.dart';
import 'screens/student/diary_screen.dart';
import 'screens/student/progress_screen.dart';
import 'screens/student/exercises_screen.dart';
import 'screens/student/mood_survey_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService.initialize();
  } catch (e) {
    debugPrint("Error al inicializar: $e");
  }

  runApp(const BridgeMindApp());
}

class BridgeMindApp extends StatelessWidget {
  const BridgeMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bridge Mind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C5FE6),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1040),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login-student': (context) => const LoginScreen(role: 'student'),
        '/login-parent': (context) => const LoginScreen(role: 'parent'),
        '/home-student': (context) => const HomeStudentScreen(),
        '/chat': (context) => const ChatScreen(),
        '/home-parent': (context) => HomeParentScreen(),
        '/profile-student': (context) => ProfileStudentScreen(),
        '/link-student': (context) => LinkStudentScreen(),
        '/diary': (context) => const DiaryScreen(),
        '/progress': (context) => const ProgressScreen(),
        '/exercises': (context) => const ExercisesScreen(),
        '/survey': (context) => const SurveyScreen(),
      },
    );
  }
}