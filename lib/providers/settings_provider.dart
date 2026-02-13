import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const _kCurrency = 'currency';

  String currency = 'GNF';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    currency = prefs.getString(_kCurrency) ?? 'GNF';
    notifyListeners();
  }

  Future<void> setCurrency(String value) async {
    final prefs = await SharedPreferences.getInstance();
    currency = value;
    await prefs.setString(_kCurrency, value);
    notifyListeners();
  }
}
