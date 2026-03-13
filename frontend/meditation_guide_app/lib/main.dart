import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';

void main() 
{
  runApp(const MeditationGuideApp());
}

class MeditationGuideApp extends StatelessWidget 
{
  const MeditationGuideApp({super.key});

  @override
  Widget build(BuildContext context) 
  {
    return MaterialApp(

      title: 'Meditation Guide',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        primaryColor: const Color(0xFF4CAF50),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          primary: const Color(0xFF4CAF50),
          secondary: const Color(0xFF81C784),
          surface: const Color(0xFFF1F8F4),
        ),

        scaffoldBackgroundColor: const Color(0xFFF1F8F4),

        fontFamily: 'Roboto',

        appBarTheme: const AppBarTheme(

          backgroundColor: Colors.transparent,

          elevation: 0,

          iconTheme: IconThemeData(color: Color(0xFF2E7D32)),

          titleTextStyle: TextStyle(
            color: Color(0xFF2E7D32),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),

        ),

        useMaterial3: true,
        
      ),

      initialRoute: '/',

      routes: 
      {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
