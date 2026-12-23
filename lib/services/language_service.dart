import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageService{
  //tengah pegang current language
  static final ValueNotifier<Locale>locale = ValueNotifier(const Locale('en'));
  static const String _key = 'language_code';

  //read the language kita pilih
  static Future<void> load() async{
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code !=null){
      locale.value = Locale(code);
    }
  }
  //change language now and saved it for next time
  static Future<void> setLanguage(String code) async {
    locale.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, code);
  }
}