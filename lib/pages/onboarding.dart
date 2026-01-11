import 'package:exptracker/pages/login.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../styles/colors.dart';
import '../styles/styles.dart';
import 'home.dart';

class onBoarding extends StatefulWidget {
  const onBoarding({super.key});

  @override
  State<onBoarding> createState() => _onBoardingState();
}

class _onBoardingState extends State<onBoarding> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColorYellow,
      body: Container(
        margin: EdgeInsets.fromLTRB(
          0,
          MediaQuery.of(context).size.height * 0.13,
          0,
          0,
        ),

        child: Column(
          children: [
            Image.asset(
              'assets/images/onboard.png',

              fit: BoxFit.cover,
            ),
            SizedBox(height: 15,),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(10),
                padding: EdgeInsets.fromLTRB(20, 30, 20, 20),

                width: MediaQuery.of(context).size.width,
                decoration: Styles.roundedWhiteBoxStyle,
                child: Column(
                  children: [
                    Text(
                      "Manage your daily \nlife expenses",
                      style: Styles.txtBoldBlack,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    Text(
                      "Expense Tracker is a simple and efficient personal finance management app that  allows you to track your daily expenses and income",
                      textAlign: TextAlign.center,
                      style: Styles.txtGreySmall,
                    ),
                    SizedBox(height: 40),
                    Container(
                      height: 55,
                      width: MediaQuery.of(context).size.width,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.themeColorOrange,
                          elevation: 2,
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (BuildContext context)=>loginScreen()));

                        },
                        child: Text("Get Started", style: Styles.txtBtnWhite),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
