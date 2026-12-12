import 'package:go_router/go_router.dart';
import 'package:habit_tracker/features/habits/presentation/habit_screen.dart';
import 'package:material_ui/material_ui.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HabitScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const Text('AddHabitScreen'),
        ),
      ],
    ),
  ],
);
