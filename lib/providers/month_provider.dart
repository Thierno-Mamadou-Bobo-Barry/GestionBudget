import 'package:flutter/material.dart';

class MonthProvider extends ChangeNotifier {
  // On stocke juste le "premier jour du mois"
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  void setMonth(DateTime monthStart) {
    selectedMonth = DateTime(monthStart.year, monthStart.month, 1);
    notifyListeners();
  }
}
