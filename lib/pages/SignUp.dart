import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:random_string/random_string.dart';

import '../services/dbService.dart';
import '../services/sharedPref.dart';
import '../styles/colors.dart';
import '../styles/styles.dart';
import 'home.dart';
import 'login.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  String name = "";
  String email = "";
  String pwd = "";


  bool isLoading=false;

  clsShared csPref = new clsShared();

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwdController = TextEditingController();

  registration() async {
    if (_pwdController.text != "" &&
        _nameController.text != "" &&
        _emailController.text != "") {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(email: email, password: pwd);
        final String ID = randomAlphaNumeric(10);
        print("id:$ID");
        print("one");
        await csPref.setSharedValString("uname", name);
        await csPref.setSharedValString("email", email);

        print("two");


        Map<String, dynamic> userInfoMap = {
          "Name": name,
          "Email": email,
          "UId":ID

        };
        print("three");


        await DatabaseMethods().addUserDetail(userInfoMap, userCredential);
        print("four");
        setState(() {
          isLoading=false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User registered successfully!"),
            backgroundColor: AppColors.themeColorGreen,
          ),
        );
        print("five");

        Navigator.push(
          context,
          MaterialPageRoute(builder: (BuildContext context) => HomeScreen()),
        );
      } on FirebaseException catch (e) {
        if (e.code == 'weak-password') {
          setState(() {
            isLoading=false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Password provided is too weak"),
              backgroundColor: AppColors.themeColorRed,
            ),
          );
        } else if (e.code == "email-already-in-use") {
          setState(() {
            isLoading=false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account already exists'),
              backgroundColor: AppColors.themeColorRed,
            ),
          );
        }
      }
    }
  }

  void checkValue(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        name = _nameController.text;
        email = _emailController.text;
        pwd = _pwdController.text;
        isLoading=true;
      });
    }
    registration();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColorYellow,

      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.fromLTRB(17, 45, 17, 5),
          child: Column(
            children: [
              Image.asset(
                'assets/images/budget.png',
                height: MediaQuery.of(context).size.height * 0.3,
                width: MediaQuery.of(context).size.width * 0.7,
                fit: BoxFit.fill,
              ),
              Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    SizedBox(height: 7),

                    Center(
                      child: Text(
                        "Create Account!",
                        style: Styles.txtBoldBlack,
                      ),
                    ),
                    SizedBox(height: 20),
            Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Name", style: Styles.txtBoldBlackMid),
                SizedBox(height: 5),
                SizedBox(
                  height: 50,
                  child: TextFormField(
                    cursorColor: AppColors.themeColortxtField,
                    controller: _nameController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your Name";
                      }
                      return null;
                    },
                    decoration: Styles().txtFormFieldStyle(
                      label: 'Enter Name',
                      icon: Icons.person,
                    ),
                  ),
                ),
                SizedBox(height: 15),

                Text("Email", style: Styles.txtBoldBlackMid),
                SizedBox(height: 5),
                SizedBox(
                  height: 50,
                  child: TextFormField(
                    controller: _emailController,
                    cursorColor: AppColors.themeColortxtField,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your Email";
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
                    controller: _pwdController,
                    cursorColor: AppColors.themeColortxtField,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your Password";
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
                    child: Text("SignUp", style: Styles.txtBtnWhite),
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: Styles.txtBoldBlackSmall,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (BuildContext context) =>
                                loginScreen(),
                          ),
                        );
                      },
                      child: Text("Login", style: Styles.txtBoldOrangeMid),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ))
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
