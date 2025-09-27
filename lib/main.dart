import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/config/router/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Project Aplikasi Kripto",
      theme: ThemeData(primarySwatch: Colors.blue),
      routerConfig: router,
    );
  }
}
