import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseMethods{

  Future addUserDetail(Map<String,dynamic> userInfoMap,UserCredential userCredential) async{
    return await FirebaseFirestore.instance.collection("users").doc(userCredential.user!.uid).set(userInfoMap);
  }


  Future addUserExpense(Map<String,dynamic> userExpense) async{
    String uid = FirebaseAuth.instance.currentUser!.uid;
    return await FirebaseFirestore.instance.collection("users").doc(uid).collection("Expense").add(userExpense);
  }

  Future addUserIncome(Map<String,dynamic> userIncome) async{
    String uid = FirebaseAuth.instance.currentUser!.uid;
    return await FirebaseFirestore.instance.collection("users").doc(uid).collection("Income").add(userIncome);
  }


  Future addProduct(Map<String,dynamic> productInfoMap,String categoryName) async{
    return await FirebaseFirestore.instance.collection(categoryName).add(productInfoMap);
  }
}