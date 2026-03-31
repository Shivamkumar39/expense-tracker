import 'package:flutter/material.dart';

import '../presentation/auth_screen/auth_gate.dart';
import '../presentation/expenses_screen/expenses_screen.dart';
import '../presentation/more_screen/more_screen.dart';
import '../presentation/report_screen/report_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String expensesScreen = '/expenses-screen';
  static const String reportsScreen = '/reports-screen';
  static const String moreScreen = '/more-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const AuthGate(),
    expensesScreen: (context) => const ExpensesScreen(),
    reportsScreen: (context) => const ReportsScreen(),
    moreScreen: (context) => const MoreScreen(),
  };
}