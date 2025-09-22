import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/pages/auth/login_screen.dart';
import 'package:food_delivery_app/pages/screen/app_main_screen.dart';
import 'package:food_delivery_app/pages/screen/onboarding_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: "https://sxefkpzmebiepoubuhpb.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN4ZWZrcHptZWJpZXBvdWJ1aHBiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTcyMzg5MTMsImV4cCI6MjA3MjgxNDkxM30.Ty6rXa46ImrtPDe5NK7jEYztt5MHUlqAeeEyP6_qYkU",
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(), 
      ),
    );
  }
}

// SplashScreen 
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 3)); 

    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool("onboarding_seen") ?? false;

    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    if (!seenOnboarding) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else if (session != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AppMainScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Lottie.asset(
          "assets/lottie/delivery_guy.json",
          width: 200,
          height: 200,
          fit: BoxFit.contain,
          repeat: true,
        ),
      ),
    );
  }
}

//AuthCheck 
class AuthCheck extends StatelessWidget {
  final supabase = Supabase.instance.client;
  AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = supabase.auth.currentSession;
        if (session != null) {
          return AppMainScreen(); 
        } else {
          return LoginScreen(); 
        }
      },
    );
  }
}
