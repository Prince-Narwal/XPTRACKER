import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exptracker/pages/SignUp.dart';
import 'package:exptracker/services/sharedPref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import '../styles/colors.dart';
import '../styles/styles.dart';
import 'home.dart';

class loginScreen extends StatefulWidget {
  const loginScreen({super.key});

  @override
  State<loginScreen> createState() => _loginScreenState();
}

class _loginScreenState extends State<loginScreen> {
  String email = "";
  String password = "";

  bool isLoading = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController pwdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final clsShared csPref = clsShared();

  void checkValue(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      setState(() {
        email = emailController.text;
        password = pwdController.text;
        isLoading = true;
      });
    }
    siginIn();
  }

  Future<String> storeUserSfDetails(String userName, String email, String uID) async {
    await csPref.setSharedValString('uName', userName);
    await csPref.setSharedValString('email', email);
    await csPref.setSharedValString('uID', uID);
    return "success";
  }

  siginIn() async {
    if (email.isNotEmpty && password.isNotEmpty) {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        String username = "User"; // Default fallback
        String uID = "";

        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        // This will tell you exactly what's wrong
        if (!userDoc.exists) {
          print(
            " ERROR: No document found at users/${userCredential.user!.uid}",
          );
        } else {
          print(" SUCCESS: Document data: ${userDoc.data()}");
        }

        if (userDoc.exists) {
          setState(() {
            username = userDoc.get('Name');
            email = userDoc.get('Email');
            uID = FirebaseAuth.instance.currentUser!.uid;
            ;
          });
          await storeUserSfDetails(username, email, uID);
          print("username");
          print(username);
        }
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User logged in successfully!"),
            backgroundColor: AppColors.themeColorGreen,
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(builder: (BuildContext context) => HomeScreen()),
        );
      } on FirebaseException catch (e) {
        setState(() {
          isLoading = false;
        });
        print('error in login');
        print(e);
        if (e.code == 'user-not-found') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Invalid email or password"),
              backgroundColor: AppColors.themeColorRed,
            ),
          );
        } else if (e.code == 'wrong-password') {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Wrong password provided by the User"),
              backgroundColor: AppColors.themeColorRed,
            ),
          );
        } else {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Invalid email or password"),
              backgroundColor: AppColors.themeColorRed,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        SystemNavigator.pop();
        return Future.value(false);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColorYellow,

        body: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.fromLTRB(17, 45, 17, 5),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/budget.png',
                  height: MediaQuery.of(context).size.height * 0.35,
                  width: MediaQuery.of(context).size.width * 0.8,
                  fit: BoxFit.fill,
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      SizedBox(height: 7),

                      Center(
                        child: Text(
                          "Welcome Back!",
                          style: Styles.txtBoldBlack,
                        ),
                      ),
                      SizedBox(height: 20),

                      Text("Email", style: Styles.txtBoldBlackMid),
                      SizedBox(height: 5),
                      SizedBox(
                        height: 50,
                        child: TextFormField(
                          controller: emailController,
                          cursorColor: AppColors.themeColortxtField,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter email";
                            }
                            return null;
                          },

                          decoration: Styles().txtFormFieldStyle(
                            label: 'Enter Email',
                            icon: Icons.mail,
                          ),
                        ),
                      ),
                      SizedBox(height: 15),

                      Text("Password", style: Styles.txtBoldBlackMid),
                      SizedBox(height: 5),
                      SizedBox(
                        height: 50,
                        child: TextFormField(
                          obscureText: true,
                          controller: pwdController,
                          cursorColor: AppColors.themeColortxtField,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter email";
                            }
                            return null;
                          },

                          decoration: Styles().txtFormFieldStyle(
                            label: 'Enter Password',
                            icon: Icons.password,
                          ),
                        ),
                      ),
                      SizedBox(height: 30),

                      isLoading == true
                          ? Center(
                              child: SpinKitCircle(
                                color: AppColors.themeColorOrange,
                                size: 45,
                              ),
                            )
                          : Container(
                              height: 55,
                              width: MediaQuery.of(context).size.width,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.themeColorOrange,
                                  elevation: 2,
                                ),
                                onPressed: () {
                                  checkValue(context);
                                },
                                child: Text("Login", style: Styles.txtBtnWhite),
                              ),
                            ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: Styles.txtBoldBlackSmall,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (BuildContext context) =>
                                      SignUpScreen(),
                                ),
                              );
                            },
                            child: Text(
                              "SignUp",
                              style: Styles.txtBoldOrangeMid,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
