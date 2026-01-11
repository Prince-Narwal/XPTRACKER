import 'package:exptracker/pages/SignUp.dart';
import 'package:exptracker/pages/SplashScreen.dart';
import 'package:exptracker/pages/login.dart';
import 'package:exptracker/pages/onboarding.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(

      ),
      home: splashScreen(),//for dev only
      // home: onBoarding(),//must
    );
  }
}

