import 'package:go_router/go_router.dart';
import 'package:habit_tracker/features/habits/presentation/add_habit_screen.dart';
import 'package:habit_tracker/features/habits/presentation/habit_detail_screen.dart';
import 'package:habit_tracker/features/habits/presentation/habit_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HabitScreen(),
      routes: [
        GoRoute(
          path: 'add',
          builder: (context, state) => const AddHabitScreen(),
        ),
        GoRoute(
          path: 'habit/:id',
          builder: (context, state) =>
              HabitDetailScreen(id: state.pathParameters['id']!),
        ),
      ],
    ),
  ],
);
