import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Reads assets/app_config.json.
class AppConfig {
  static late Map<String, dynamic> data;

  static Future<void> load() async {
    data = jsonDecode(await rootBundle.loadString('assets/app_config.json'));
  }

  static String get name => data['name'] as String;
  static String get welcomeText => data['welcomeText'] as String;
  static bool get rtl => data['rtl'] == true;
  static List get screens => data['screens'] as List;
  static List get items => data['items'] as List;
  static Color get primaryColor =>
      Color(int.parse('FF${(data['primaryColor'] as String).substring(1)}', radix: 16));
}
