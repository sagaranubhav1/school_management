import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:school_management/app.dart';
import 'package:school_management/core/utils/csv_export.dart';
import 'package:school_management/core/widgets/app_shimmer.dart';
import 'package:school_management/data/campus_store.dart';
import 'package:school_management/domain/entities/enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PageRevealCache.reset();
  });

  testWidgets('shows Atrium login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AtriumApp()));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Enter campus'), findsOneWidget);
  });

  testWidgets('admin can open the campus dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AtriumApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();

    expect(find.text('Good day, Meera'), findsOneWidget);
    expect(find.text('Needs attention'), findsOneWidget);
  });

  testWidgets('dashboard shows a shimmer skeleton before content', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AtriumApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin'));
    await tester.pump();
    for (
      var i = 0;
      i < 20 && find.byType(DashboardPageSkeleton).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(find.byType(DashboardPageSkeleton), findsOneWidget);
    expect(find.text('Needs attention'), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('Needs attention'), findsOneWidget);
  });

  testWidgets('optimized shimmer paints page skeletons without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AppShimmer(child: CalendarPageSkeleton()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));

    expect(find.byType(CalendarPageSkeleton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('each campus page maps to its own skeleton layout', () {
    expect(PageSkeletons.forPath('/'), isA<DashboardPageSkeleton>());
    expect(PageSkeletons.forPath('/students'), isA<StudentsPageSkeleton>());
    expect(
      PageSkeletons.forPath('/students/stu-1'),
      isA<StudentDetailPageSkeleton>(),
    );
    expect(PageSkeletons.forPath('/staff'), isA<StaffPageSkeleton>());
    expect(PageSkeletons.forPath('/admissions'), isA<AdmissionsPageSkeleton>());
    expect(PageSkeletons.forPath('/attendance'), isA<AttendancePageSkeleton>());
    expect(PageSkeletons.forPath('/timetable'), isA<TimetablePageSkeleton>());
    expect(PageSkeletons.forPath('/courses'), isA<CoursesPageSkeleton>());
    expect(
      PageSkeletons.forPath('/assignments'),
      isA<AssignmentsPageSkeleton>(),
    );
    expect(PageSkeletons.forPath('/gradebook'), isA<GradebookPageSkeleton>());
    expect(PageSkeletons.forPath('/exams'), isA<ExamsPageSkeleton>());
    expect(PageSkeletons.forPath('/fees'), isA<FeesPageSkeleton>());
    expect(PageSkeletons.forPath('/library'), isA<LibraryPageSkeleton>());
    expect(PageSkeletons.forPath('/transport'), isA<TransportPageSkeleton>());
    expect(PageSkeletons.forPath('/hostel'), isA<HostelPageSkeleton>());
    expect(PageSkeletons.forPath('/health'), isA<HealthPageSkeleton>());
    expect(PageSkeletons.forPath('/behavior'), isA<BehaviorPageSkeleton>());
    expect(PageSkeletons.forPath('/leave'), isA<LeavePageSkeleton>());
    expect(PageSkeletons.forPath('/notices'), isA<NoticesPageSkeleton>());
    expect(PageSkeletons.forPath('/messages'), isA<MessagesPageSkeleton>());
    expect(PageSkeletons.forPath('/calendar'), isA<CalendarPageSkeleton>());
    expect(PageSkeletons.forPath('/meetings'), isA<MeetingsPageSkeleton>());
    expect(PageSkeletons.forPath('/consents'), isA<ConsentsPageSkeleton>());
    expect(PageSkeletons.forPath('/canteen'), isA<CanteenPageSkeleton>());
    expect(PageSkeletons.forPath('/inventory'), isA<InventoryPageSkeleton>());
    expect(PageSkeletons.forPath('/visitors'), isA<VisitorsPageSkeleton>());
    expect(PageSkeletons.forPath('/hr'), isA<HrPageSkeleton>());
    expect(PageSkeletons.forPath('/placements'), isA<PlacementsPageSkeleton>());
    expect(PageSkeletons.forPath('/alumni'), isA<AlumniPageSkeleton>());
    expect(PageSkeletons.forPath('/warnings'), isA<WarningsPageSkeleton>());
    expect(PageSkeletons.forPath('/reports'), isA<ReportsPageSkeleton>());
    expect(PageSkeletons.forPath('/settings'), isA<SettingsPageSkeleton>());
    expect(PageSkeletons.forPath('/profile'), isA<StudentDetailPageSkeleton>());
  });

  test('csv export writes a file on desktop', () async {
    final temp = await Directory.systemTemp.createTemp('atrium-csv');
    addTearDown(() => temp.delete(recursive: true));
    PathProviderPlatform.instance = _FakePathProvider(temp.path);

    final result = await exportCsvFile(
      filename: 'campus-snapshot.csv',
      csv: 'metric,value\nstudents,8',
    );

    final file = File('${temp.path}/campus-snapshot.csv');
    expect(await file.exists(), isTrue);
    expect(await file.readAsString(), 'metric,value\nstudents,8');
    expect(result.message, contains(file.path));
  });

  test('campus store scopes teacher students and supports new workflows', () {
    final store = CampusStore.seeded();
    final teacher = store.users.firstWhere(
      (user) => user.role == UserRole.teacher,
    );
    final visible = store.studentsFor(teacher);

    expect(
      visible.every(
        (student) =>
            student.program == 'Grade 10' ||
            student.program == 'B.Sc Computer Science',
      ),
      isTrue,
    );
    expect(store.findStudent('missing'), isNull);

    store.addIncident(
      studentId: 'stu-1',
      category: 'House contribution',
      points: 3,
      note: 'Helped set up assembly.',
      actor: teacher.name,
    );
    expect(store.incidents.first.studentId, 'stu-1');

    store.adjustInventory('invt-1', 10, 'Meera Kapoor');
    expect(
      store.inventory.firstWhere((item) => item.id == 'invt-1').quantity,
      28,
    );

    store.processPayroll('pay-3', 'Rohit Malhotra');
    expect(
      store.payroll.firstWhere((record) => record.id == 'pay-3').status,
      'Processed',
    );
  });
}

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);

  final String root;

  @override
  Future<String?> getDownloadsPath() async => root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
}
