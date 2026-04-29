import 'package:flutter/material.dart';
import '../views/pages/login_page.dart';
import '../views/pages/dashboard_page.dart';
import '../views/pages/add_book_page.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const LoginPage(),
    '/member': (context) => const DashboardPage(),
    '/admin': (context) => const DashboardPage(),
    '/admin/add-book': (context) => const AddBookPage(),
  };
}
