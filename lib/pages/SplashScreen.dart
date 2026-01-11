import 'package:exptracker/pages/home.dart';
import 'package:exptracker/pages/login.dart';
import 'package:exptracker/pages/onboarding.dart';
import 'package:exptracker/services/sharedPref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../expQuotes.dart';
import '../styles/colors.dart';

class splashScreen extends StatefulWidget {
  const splashScreen({super.key});

  @override
  State<splashScreen> createState() => _splashScreenState();
}

class _splashScreenState extends State<splashScreen> {
  final clsShared csPref = clsShared();
  String uId = "";

  void initState() {
    csPref.getSharedValString("uID").then((value) {
      setState(() {
        uId = value;
      });
      print("uId");
      print(uId);

      redirect();
    });

    super.initState();
  }

  redirect() async {
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) =>  
              (uId.isNotEmpty || uId != "") ? HomeScreen() : onBoarding(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColorYellow,
      body: Container(
        height: MediaQuery.of(context).size.height,
        alignment: Alignment.center,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              Image.asset(
                'assets/images/splash.png',
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.4,
                fit: BoxFit.fill,
              ),
              Container(
                width: double.infinity,
                margin: EdgeInsets.all(17),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.themeColorOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.themeColorOrange,
                    width: 0.5,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.format_quote,
                      color: AppColors.themeColorOrange,
                      size: 40,
                    ),
                    Text(
                      ExpenseQuotes.getRandomQuote(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              SpinKitCircle(color: AppColors.themeColorOrange, size: 100),
            ],
          ),
        ),
      ),
    );
  }
}
