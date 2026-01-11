
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exptracker/pages/home.dart';
import 'package:exptracker/services/sharedPref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../styles/colors.dart';
import '../styles/styles.dart';
import 'expense.dart';
import 'login.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  clsShared csPref = new clsShared();
  String uName = "";
  String email = "";

  void fetchUserSfDetails() async {
    csPref.getSharedValString("uName").then((value){
      setState(() {
        uName=value;
      });
    });

    csPref.getSharedValString("email").then((value){
      setState(() {
        email=value;
      });
    });



  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Logout",style: Styles.txtBoldBlackMid,),
          content:  Text("Are you sure you want to log out?",style: Styles.txtBoldBlackSmall,),
          actions: [
            // Cancel Button
          Container(
            decoration: Styles.cancelBtnStyle,
            child:   TextButton(
              child:   Text("Cancel",style: Styles.txtMidWhiteSmall,),
              onPressed: () => Navigator.of(context).pop(), // Closes the dialog
            ),
          ),
            // Logout Button
            Container(
              decoration: Styles.redBtnStyle,
              child: TextButton(
                child:   Text(
                  "Logout",
                  style: Styles.txtMidWhiteSmall
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  await csPref.clear();
                  // Close dialog and redirect to login screen
                  Navigator.of(context).pop();
                  Navigator.push(context, MaterialPageRoute(builder: (BuildContext context)=>loginScreen()));
                },
              ),
            )
          ],
        );
      },
    );
  }


  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Account",style: Styles.txtBoldBlackMid,),
          content:  Text("Are you sure you want to delete your account permanently?",style: Styles.txtBoldBlackSmall,),
          actions: [
            // Cancel Button
          Container(
            decoration: Styles.cancelBtnStyle,
            child:   TextButton(
              child:   Text("Cancel",style: Styles.txtMidWhiteSmall,),
              onPressed: () => Navigator.of(context).pop(), // Closes the dialog
            ),
          ),
            // Logout Button
            Container(
              decoration: Styles.redBtnStyle,
              child: TextButton(
                child:   Text(
                  "Delete",
                  style: Styles.txtMidWhiteSmall
                ),
                onPressed: () async {
                  deleteUserAccount();
                  _deleteUserFirestoreData();


                  await FirebaseAuth.instance.signOut();
                  await csPref.clear();
                  // Close dialog and redirect to login screen
                  Navigator.of(context).pop();
                  Navigator.push(context, MaterialPageRoute(builder: (BuildContext context)=>loginScreen()));
                },
              ),
            )
          ],
        );
      },
    );
  }

  Future<void> deleteUserAccount() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // 1. Delete their data from Firestore first (optional but recommended)
        await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();

        // 2. Delete the Auth record
        await user.delete();

        print("Account Deleted Successfully");
        // Navigate to Login Screen here
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        print('The user must re-authenticate before this operation can be executed.');
        // You may need to ask the user to log in again here.
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> _deleteUserFirestoreData() async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    var batch = FirebaseFirestore.instance.batch();

    // 1. Get all expenses
    var expenses = await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('Expense').get();
    for (var doc in expenses.docs) {
      batch.delete(doc.reference);
    }

    // 2. Get all income
    var income = await FirebaseFirestore.instance
        .collection('users').doc(uid).collection('Income').get();
    for (var doc in income.docs) {
      batch.delete(doc.reference);
    }

    // 3. Delete the main user doc
    batch.delete(FirebaseFirestore.instance.collection('users').doc(uid));

    // Commit the batch
    await batch.commit();
  }

  @override
  void initState() {
    fetchUserSfDetails();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: (){
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (BuildContext context)=>HomeScreen()));
        return Future.value(false);
      },

      child: Scaffold(
      backgroundColor: AppColors.themeColorWhite,
      body: Container(
        padding: EdgeInsets.fromLTRB(15, 40, 15, 15),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () =>Navigator.pushReplacement(context, MaterialPageRoute(builder: (BuildContext context)=>HomeScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.themeColorOrange,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.themeColorWhite,
                        size: 22,
                      ),
                    ),
                  ),
                ),

                Text("Profile", style: Styles.txtBoldBlack),
              ],
            ),

            SizedBox(height: 15),

            ClipRRect(
              borderRadius: BorderRadius.circular(35),

              child: Image.asset(
                'assets/images/user.png',
                height: 120,
                width: 120,
                fit: BoxFit.cover,
              ),
            ),

            SizedBox(height: 40),

            Container(
              padding: EdgeInsets.all(13),
              decoration: Styles.profileBoxStyle,
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    color: AppColors.themeColorWhite,
                    size: 30,
                  ),
                  SizedBox(width: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text("Name",style: Styles.txtBoldBlackSmall,),
                      Text(uName, style: Styles.txtMidWhite),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            Container(
              padding: EdgeInsets.all(13),
              decoration: Styles.profileBoxStyle,
              child: Row(
                children: [
                  Icon(Icons.email, color: AppColors.themeColorWhite, size: 30),
                  SizedBox(width: 15),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text("Email",style: Styles.txtBoldBlackSmall,),
                      Text(email, style: Styles.txtMidWhite),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            GestureDetector(
              onTap: (){
                Navigator.push(context, MaterialPageRoute(builder: (BuildContext context)=>ExpenseScreen(referrer: "expense",)));
              },
              child: Container(
                padding: EdgeInsets.all(13),
                decoration: Styles.profileBoxStyle,
                child: Row(
                  children: [
                    Icon(
                      Icons.wallet_outlined,
                      color: AppColors.themeColorWhite,
                      size: 30,
                    ),
                    SizedBox(width: 15),
                    Text("Add Expense", style: Styles.txtMidWhite),
                    Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.themeColorWhite,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (BuildContext context)=>ExpenseScreen(referrer: "income",)));

              },
              child: Container(
                padding: EdgeInsets.all(13),
                decoration: Styles.profileBoxStyle,
                child: Row(
                  children: [
                    Icon(
                      Icons.currency_rupee,
                      color: AppColors.themeColorWhite,
                      size: 30,
                    ),
                    SizedBox(width: 15),
                    Text("Add Income", style: Styles.txtMidWhite),
                    Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.themeColorWhite,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            GestureDetector(
              onTap: (){
                _showLogoutDialog(context);

              },
              child: Container(
                padding: EdgeInsets.all(13),
                decoration: Styles.profileBoxStyle,
                child: Row(
                  children: [
                    Icon(
                      Icons.logout_outlined,
                      color: AppColors.themeColorWhite,
                      size: 30,
                    ),
                    SizedBox(width: 15),
                    Text("LogOut", style: Styles.txtMidWhite),
                    Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.themeColorWhite,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            GestureDetector(
              onTap: (){
                _showDeleteDialog(context);
              },
              child: Container(
                padding: EdgeInsets.all(13),
                decoration: Styles.profileBoxStyle,
                child: Row(
                  children: [
                    Icon(
                      Icons.delete,
                      color: AppColors.themeColorWhite,
                      size: 30,
                    ),
                    SizedBox(width: 15),
                    Text("Delete Account", style: Styles.txtMidWhite),
                    Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.themeColorWhite,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),);
  }
}
