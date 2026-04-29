import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jtrjwggobxwhgvclmuys.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imp0cmp3Z2dvYnh3aGd2Y2xtdXlzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU1NzY4ODMsImV4cCI6MjA5MTE1Mjg4M30.R5Su0A57GYo-xXYSHDo9qRGli-yzQLQLi8lX3s3UCS0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // halaman pertama
      initialRoute: '/',

      // 🔥 ROUTES DARI FILE TERPISAH
      routes: AppRoutes.routes,

      // 🔥 fallback kalau route tidak ditemukan
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text("Halaman tidak ditemukan")),
          ),
        );
      },
    );
  }
}
