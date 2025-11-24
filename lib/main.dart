import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:safeswim/view/RescueGuide.dart';
import 'package:safeswim/view/WeatherAlerts.dart';
import 'package:safeswim/view/accueil.dart';
import 'package:safeswim/view/forgotpassword.dart';
import 'package:safeswim/view/home.dart';
import 'package:safeswim/view/login.dart';
import 'package:safeswim/view/signup.dart';
import 'package:safeswim/view/main_screen.dart'; // Importez votre nouvelle page MainScreen
import 'firebase_options.dart'; // Importez vos options Firebase

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safe Swim',
      initialRoute: '/',
      routes: {
        '/login': (context) => LoginPage(), // Page de connexion
        '/signup': (context) => SignupPage(), // Page d'inscription
        '/forgotpassword': (context) => ForgotPasswordPage(),
        '/': (context) => Home(), // Page d'accueil
        '/main': (context) => MainScreen(), // Page principale avec la navbar
        '/RescueGuide':(context)  => RescueGuidePage(),
        '/WeatherAlerts':(context)  => WeatherAlertsPage(),


      },
    );
  }
}
