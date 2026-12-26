import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/academics/presentation/academics_pages.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/campus/presentation/campus_pages.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/life/presentation/life_pages.dart';
import '../../features/ops/presentation/ops_pages.dart';
import '../../features/people/presentation/people_pages.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../access/campus_access.dart';
import '../di/providers.dart';
import 'nav_config.dart';

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    opaque: true,
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 140),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: Material(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: child,
        ),
      );
    },
  );
}

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh(ref);
  ref.onDispose(refresh.dispose);
  var pendingLocation = '/';

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;
      if (auth.restoring) {
        if (location != '/splash' && location != '/login') {
          pendingLocation = state.uri.path.isEmpty ? '/' : state.uri.path;
        }
        return location == '/splash' ? null : '/splash';
      }
      if (location == '/splash') {
        if (!auth.isAuthenticated) return '/login';
        final next = pendingLocation;
        pendingLocation = '/';
        return next;
      }

      final loggedIn = auth.isAuthenticated;
      final loggingIn = location == '/login';
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/';
      if (loggedIn) {
        if (location.startsWith('/students/')) {
          final id = location.split('/').last;
          if (CampusAccess.canOpenStudent(
            ref.read(campusRepositoryProvider),
            auth.user!,
            id,
          )) {
            return null;
          }
        }
        final allowed = navFor(auth.user!.role).any((item) {
          if (item.path == '/') return location == '/';
          return location == item.path || location.startsWith('${item.path}/');
        });
        if (!allowed && location != '/login') return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _fadePage(state, const SplashPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _fadePage(state, const LoginPage()),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder:
                (context, state) => _fadePage(state, const DashboardPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder:
                (context, state) => _fadePage(state, const ProfilePage()),
          ),
          GoRoute(
            path: '/students',
            pageBuilder:
                (context, state) => _fadePage(state, const StudentsPage()),
          ),
          GoRoute(
            path: '/students/:id',
            pageBuilder:
                (context, state) => _fadePage(
                  state,
                  StudentDetailPage(studentId: state.pathParameters['id']!),
                ),
          ),
          GoRoute(
            path: '/staff',
            pageBuilder:
                (context, state) => _fadePage(state, const StaffPage()),
          ),
          GoRoute(
            path: '/admissions',
            pageBuilder:
                (context, state) => _fadePage(state, const AdmissionsPage()),
          ),
          GoRoute(
            path: '/attendance',
            pageBuilder:
                (context, state) => _fadePage(state, const AttendancePage()),
          ),
          GoRoute(
            path: '/timetable',
            pageBuilder:
                (context, state) => _fadePage(state, const TimetablePage()),
          ),
          GoRoute(
            path: '/courses',
            pageBuilder:
                (context, state) => _fadePage(state, const CoursesPage()),
          ),
          GoRoute(
            path: '/assignments',
            pageBuilder:
                (context, state) => _fadePage(state, const AssignmentsPage()),
          ),
          GoRoute(
            path: '/gradebook',
            pageBuilder:
                (context, state) => _fadePage(state, const GradebookPage()),
          ),
          GoRoute(
            path: '/exams',
            pageBuilder:
                (context, state) => _fadePage(state, const ExamsPage()),
          ),
          GoRoute(
            path: '/fees',
            pageBuilder: (context, state) => _fadePage(state, const FeesPage()),
          ),
          GoRoute(
            path: '/library',
            pageBuilder:
                (context, state) => _fadePage(state, const LibraryPage()),
          ),
          GoRoute(
            path: '/transport',
            pageBuilder:
                (context, state) => _fadePage(state, const TransportPage()),
          ),
          GoRoute(
            path: '/hostel',
            pageBuilder:
                (context, state) => _fadePage(state, const HostelPage()),
          ),
          GoRoute(
            path: '/health',
            pageBuilder:
                (context, state) => _fadePage(state, const HealthPage()),
          ),
          GoRoute(
            path: '/behavior',
            pageBuilder:
                (context, state) => _fadePage(state, const BehaviorPage()),
          ),
          GoRoute(
            path: '/leave',
            pageBuilder:
                (context, state) => _fadePage(state, const LeavePage()),
          ),
          GoRoute(
            path: '/notices',
            pageBuilder:
                (context, state) => _fadePage(state, const NoticesPage()),
          ),
          GoRoute(
            path: '/messages',
            pageBuilder:
                (context, state) => _fadePage(state, const MessagesPage()),
          ),
          GoRoute(
            path: '/calendar',
            pageBuilder:
                (context, state) => _fadePage(state, const CalendarPage()),
          ),
          GoRoute(
            path: '/meetings',
            pageBuilder:
                (context, state) => _fadePage(state, const MeetingsPage()),
          ),
          GoRoute(
            path: '/consents',
            pageBuilder:
                (context, state) => _fadePage(state, const ConsentsPage()),
          ),
          GoRoute(
            path: '/canteen',
            pageBuilder:
                (context, state) => _fadePage(state, const CanteenPage()),
          ),
          GoRoute(
            path: '/inventory',
            pageBuilder:
                (context, state) => _fadePage(state, const InventoryPage()),
          ),
          GoRoute(
            path: '/visitors',
            pageBuilder:
                (context, state) => _fadePage(state, const VisitorsPage()),
          ),
          GoRoute(
            path: '/hr',
            pageBuilder: (context, state) => _fadePage(state, const HrPage()),
          ),
          GoRoute(
            path: '/placements',
            pageBuilder:
                (context, state) => _fadePage(state, const PlacementsPage()),
          ),
          GoRoute(
            path: '/alumni',
            pageBuilder:
                (context, state) => _fadePage(state, const AlumniPage()),
          ),
          GoRoute(
            path: '/warnings',
            pageBuilder:
                (context, state) => _fadePage(state, const WarningsPage()),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder:
                (context, state) => _fadePage(state, const ReportsPage()),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder:
                (context, state) => _fadePage(state, const SettingsPage()),
          ),
        ],
      ),
    ],
    errorBuilder:
        (context, state) => Scaffold(
          body: Center(
            child: Text(state.error?.toString() ?? 'Page not found'),
          ),
        ),
  );
});
