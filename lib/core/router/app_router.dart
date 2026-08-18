import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:geofield/features/auth/presentation/login_screen.dart';
import 'package:geofield/features/map/presentation/map_screen.dart';
import 'package:geofield/features/objects/presentation/object_detail_screen.dart';
import 'package:geofield/features/tasks/presentation/task_list_screen.dart';
import 'package:geofield/features/evidence/presentation/evidence_camera_screen.dart';
import 'package:geofield/core/router/main_navigation_screen.dart';
import 'package:geofield/features/home/presentation/home_screen.dart';
import 'package:geofield/features/user/presentation/profile_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
  static final _shellNavigatorMapKey = GlobalKey<NavigatorState>(debugLabel: 'shellMap');
  static final _shellNavigatorTasksKey = GlobalKey<NavigatorState>(debugLabel: 'shellTasks');
  static final _shellNavigatorUserKey = GlobalKey<NavigatorState>(debugLabel: 'shellUser');

  static final router = GoRouter(
    initialLocation: '/login',
    navigatorKey: _rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainNavigationScreen(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home (Placeholder)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Branch 1: Map
          StatefulShellBranch(
            navigatorKey: _shellNavigatorMapKey,
            routes: [
              GoRoute(
                path: '/dashboard', // Kept /dashboard to not break login redirect
                builder: (context, state) => const MapScreen(),
              ),
            ],
          ),
          // Branch 2: Tasks
          StatefulShellBranch(
            navigatorKey: _shellNavigatorTasksKey,
            routes: [
              GoRoute(
                path: '/tasks',
                builder: (context, state) => const TaskListScreen(),
              ),
            ],
          ),
          // Branch 3: User (Placeholder)
          StatefulShellBranch(
            navigatorKey: _shellNavigatorUserKey,
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/object/:id',
        name: 'object_detail',
        parentNavigatorKey: _rootNavigatorKey, // Overlay above bottom nav
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ObjectDetailScreen(objectId: id);
        },
      ),
      GoRoute(
        path: '/object/:id/evidence',
        name: 'evidence_camera',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return EvidenceCameraScreen(objectId: id);
        },
      ),
    ],
  );
}
