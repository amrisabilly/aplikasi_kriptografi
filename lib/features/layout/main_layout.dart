import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter_application_1/features/home/screens/home_screen.dart';
import 'package:flutter_application_1/features/kelompok/screens/kelompok_screen.dart';
import 'package:flutter_application_1/features/tentang/screens/tentang_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomePage(),
    const KelompokPage(),
    const TentangPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Color(
          0xFF0F3460,
        ), // Transparent untuk gradient background
        color: const Color.fromARGB(255, 16, 16, 25), // Warna gelap untuk bar
        buttonBackgroundColor: const Color.fromARGB(
          255,
          44,
          174,
          178,
        ), // Cyan terang untuk tombol aktif
        height: 70,
        animationDuration: const Duration(milliseconds: 300),
        animationCurve: Curves.easeInOutCubic,
        index: _currentIndex,
        items: const <Widget>[
          Icon(Icons.home_rounded, size: 32, color: Colors.white),
          Icon(Icons.group_rounded, size: 32, color: Colors.white),
          Icon(Icons.info_rounded, size: 32, color: Colors.white),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
