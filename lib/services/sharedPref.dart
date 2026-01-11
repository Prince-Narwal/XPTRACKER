import 'package:shared_preferences/shared_preferences.dart';

class clsShared{


  Future<String> setSharedValString(String key,String value) async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    return "Success";
  }

  Future<String> setSharedValInt(String key,int value) async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
    return "Success";
  }

  Future<String> getSharedValString(String key) async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    String value=await prefs.getString(key)??"";
    return value;

  }

  Future<int> getSharedValInt(String key) async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    int value=await prefs.getInt(key)??0;
    return value;
  }



  Future<void> clear() async{
    SharedPreferences prefs=await SharedPreferences.getInstance();
    await prefs.clear();

  }





}