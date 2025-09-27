import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/home/menu/screens_klasik/caesar_screen.dart';
import 'package:flutter_application_1/features/home/menu/screens_klasik/rail_fence_screen.dart';
import 'package:flutter_application_1/features/home/menu/screens_modern/block_screen.dart';
import 'package:flutter_application_1/features/home/menu/screens_modern/stream_screen.dart';
import 'package:flutter_application_1/features/home/menu/screens_super/super_screen.dart';
import 'package:flutter_application_1/features/home/screens/home_screen.dart';
import 'package:flutter_application_1/features/layout/main_layout.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/features/splash/screens/splash_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/landing',
  routes: [
    GoRoute(path: '/landing', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/main_layout',
      builder: (context, state) => const MainLayout(),
    ),
    GoRoute(path: '/caesar', builder: (context, state) => const CaesarScreen()),
    GoRoute(
      path: '/railfence',
      builder: (context, state) => const RailFenceScreen(),
    ),
    GoRoute(path: '/block', builder: (context, state) => const BlockScreen()),
    GoRoute(path: '/stream', builder: (context, state) => const StreamScreen()),
    GoRoute(path: '/super', builder: (context, state) => const SuperScreen()),
  ],
);
