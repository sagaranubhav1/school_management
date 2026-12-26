import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/access/campus_access.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/models.dart';
import '../../../domain/repositories/campus_repository.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final linked = repo.studentsFor(user);
    final selectedId = ref.watch(selectedChildProvider);
    final students =
        user.role == UserRole.parent && selectedId != null
            ? linked.where((s) => s.id == selectedId).toList()
            : linked;
    final family = students.isEmpty ? linked : students;
    final notices = CampusAccess.notices(repo, user).take(3).toList();

    return PageScaffold(
      title: _greeting(user.role, user.name),
      subtitle: _subtitle(user.role),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TodayBanner(role: user.role),
          const SizedBox(height: 16),
          const ChildSwitcher(),
          _QuickActions(role: user.role),
          const SizedBox(height: 16),
          _AttentionQueue(role: user.role),
          const SizedBox(height: 16),
          _Kpis(role: user.role, students: family),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 780;
              final left = _PrimaryPanel(role: user.role, students: family);
              final right = _SidePanel(notices: notices, role: user.role);
              if (!wide) {
                return Column(
                  children: [left, const SizedBox(height: 16), right],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: right),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _greeting(UserRole role, String name) {
    final first = name.split(' ').first;
    return switch (role) {
      UserRole.admin => 'Good day, $first',
      UserRole.teacher => 'Your classes today, $first',
      UserRole.student => 'Ready for today, $first?',
      UserRole.parent => 'Family overview',
      UserRole.accountant => 'Finance desk',
      UserRole.librarian => 'Library desk',
    };
  }

  String _subtitle(UserRole role) {
    return switch (role) {
      UserRole.admin => 'What needs attention across the campus.',
      UserRole.teacher => 'Attendance, marking, and pending work in one place.',
      UserRole.student => 'Timetable, homework, and results for this week.',
      UserRole.parent => 'Is everything on track for your children?',
      UserRole.accountant => 'Collections, dues, and payroll at a glance.',
      UserRole.librarian => 'Issues, returns, and overdue titles.',
    };
  }
}

class _TodayBanner extends ConsumerWidget {
  const _TodayBanner({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(campusRepositoryProvider);
    final weekday = DateTime.now().weekday;
    final classesToday =
        repo.timetable().where((slot) => slot.weekday == weekday).length;
    final pendingLeave =
        repo
            .leaves()
            .where((leave) => leave.status == LeaveStatus.pending)
            .length;
    final subtitle = switch (role) {
      UserRole.admin =>
        weekday >= 6
            ? '$pendingLeave leave request(s) waiting · weekend on campus'
            : '$pendingLeave leave request(s) waiting · $classesToday periods on the grid',
      UserRole.teacher =>
        weekday >= 6
            ? 'No classes scheduled today'
            : 'Teaching day · attendance still open',
      UserRole.student || UserRole.parent =>
        weekday >= 6
            ? 'Weekend on campus'
            : 'Check timetable, homework, and notices',
      UserRole.accountant =>
        '${repo.invoices().where((i) => i.status == InvoiceStatus.overdue).length} overdue invoice(s)',
      UserRole.librarian =>
        '${repo.loans().where((l) => !l.returned && l.dueOn.isBefore(DateTime.now())).length} overdue loan(s)',
    };
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.navy.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(AppIcons.today, color: AppColors.navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.date(DateTime.now()),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionQueue extends ConsumerWidget {
  const _AttentionQueue({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(campusRepositoryProvider);
    final items = switch (role) {
      UserRole.admin => [
        if (repo.invoices().any((i) => i.status == InvoiceStatus.overdue))
          ('Overdue fees need collection', '/fees', AppIcons.fees),
        if (repo.warnings().any((w) => w.level == RiskLevel.high))
          ('High-risk students need a review', '/warnings', AppIcons.warnings),
        if (repo.leaves().any((l) => l.status == LeaveStatus.pending))
          ('Leave requests are waiting', '/leave', AppIcons.leave),
        if (repo.admissions().any((a) => a.status == AdmissionStatus.interview))
          (
            'Admission interviews are scheduled',
            '/admissions',
            AppIcons.admissions,
          ),
      ],
      UserRole.teacher => [
        ('Take today’s attendance', '/attendance', AppIcons.attendance),
        if (repo.assignments().any((a) => a.submittedBy.isNotEmpty))
          ('Grade submitted homework', '/assignments', AppIcons.assignments),
      ],
      UserRole.accountant => [
        if (repo.invoices().any((i) => i.status == InvoiceStatus.overdue))
          ('Follow up overdue invoices', '/fees', AppIcons.fees),
        if (repo.payroll().any((p) => p.status == 'Pending'))
          ('Process pending payroll', '/hr', AppIcons.hr),
      ],
      UserRole.librarian => [
        if (repo.loans().any(
          (l) => !l.returned && l.dueOn.isBefore(DateTime.now()),
        ))
          ('Chase overdue library loans', '/library', AppIcons.library),
      ],
      UserRole.parent || UserRole.student => [
        if (repo.consents().any((c) => !c.answered) && role == UserRole.parent)
          ('A consent form is waiting', '/consents', AppIcons.consents),
      ],
    };
    if (items.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Needs attention'),
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(item.$3),
              title: Text(item.$1),
              trailing: const Icon(AppIcons.chevron),
              onTap: () => context.go(item.$2),
            ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final actions = switch (role) {
      UserRole.admin => [
        ('Attendance', '/attendance', AppIcons.attendance),
        ('Fees', '/fees', AppIcons.fees),
        ('Notices', '/notices', AppIcons.notices),
        ('Warnings', '/warnings', AppIcons.warnings),
      ],
      UserRole.teacher => [
        ('Attendance', '/attendance', AppIcons.attendance),
        ('Assignments', '/assignments', AppIcons.assignments),
        ('Leave', '/leave', AppIcons.leave),
        ('Timetable', '/timetable', AppIcons.timetable),
      ],
      UserRole.student || UserRole.parent => [
        ('Profile', '/profile', AppIcons.students),
        ('Timetable', '/timetable', AppIcons.timetable),
        ('Homework', '/assignments', AppIcons.assignments),
        ('Results', '/gradebook', AppIcons.gradebook),
      ],
      UserRole.accountant => [
        ('Fees', '/fees', AppIcons.fees),
        ('Payroll', '/hr', AppIcons.hr),
        ('Reports', '/reports', AppIcons.reports),
        ('Inventory', '/inventory', AppIcons.inventory),
      ],
      UserRole.librarian => [
        ('Library', '/library', AppIcons.library),
        ('Students', '/students', AppIcons.students),
        ('Notices', '/notices', AppIcons.notices),
        ('Messages', '/messages', AppIcons.messages),
      ],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick actions', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in actions)
              ActionChip(
                avatar: Icon(action.$3, size: 18),
                label: Text(action.$1),
                onPressed: () => context.go(action.$2),
              ),
          ],
        ),
      ],
    );
  }
}

class _Kpis extends ConsumerWidget {
  const _Kpis({required this.role, required this.students});

  final UserRole role;
  final List<Student> students;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(campusRepositoryProvider);
    void open(String path) => context.go(path);

    final tiles = switch (role) {
      UserRole.admin => [
        KpiTile(
          label: 'Students',
          value: '${repo.students().length}',
          icon: AppIcons.students,
          hint: 'Open student records',
          onTap: () => open('/students'),
        ),
        KpiTile(
          label: 'Attendance',
          value: '${_avgAttendance(repo.students()).toStringAsFixed(1)}%',
          icon: AppIcons.attendance,
          tone: AppColors.sage,
          hint: 'Open attendance',
          onTap: () => open('/attendance'),
        ),
        KpiTile(
          label: 'Fees due',
          value: Formatters.money(_feeDue(repo)),
          icon: AppIcons.fees,
          tone: AppColors.copper,
          hint: 'Open fees',
          onTap: () => open('/fees'),
        ),
        KpiTile(
          label: 'At risk',
          value:
              '${repo.warnings().where((w) => w.level != RiskLevel.low).length}',
          icon: AppIcons.warnings,
          tone: AppColors.danger,
          hint: 'Open early warning',
          onTap: () => open('/warnings'),
        ),
      ],
      UserRole.teacher => [
        KpiTile(
          label: 'My students',
          value: '${students.length}',
          icon: AppIcons.groups,
          hint: 'Open students',
          onTap: () => open('/students'),
        ),
        KpiTile(
          label: 'To mark',
          value: '${repo.assignments().length}',
          icon: AppIcons.assignments,
          tone: AppColors.copper,
          hint: 'Open assignments',
          onTap: () => open('/assignments'),
        ),
        KpiTile(
          label: 'Avg attendance',
          value: '${_avgAttendance(students).toStringAsFixed(1)}%',
          icon: AppIcons.attendance,
          tone: AppColors.sage,
          hint: 'Open attendance',
          onTap: () => open('/attendance'),
        ),
        KpiTile(
          label: 'Leave requests',
          value:
              '${repo.leaves().where((l) => l.status == LeaveStatus.pending).length}',
          icon: AppIcons.leave,
          hint: 'Open leave',
          onTap: () => open('/leave'),
        ),
      ],
      UserRole.student || UserRole.parent =>
        students.isEmpty
            ? [
              const KpiTile(
                label: 'Students',
                value: '0',
                icon: AppIcons.students,
                hint: 'No linked records',
              ),
            ]
            : [
              KpiTile(
                label: 'Attendance',
                value: '${students.first.attendancePct}%',
                icon: AppIcons.attendance,
                tone: AppColors.sage,
                hint: 'Open attendance',
                onTap: () => open('/attendance'),
              ),
              KpiTile(
                label: 'GPA',
                value: students.first.gpa.toStringAsFixed(1),
                icon: AppIcons.gradebook,
                hint: 'Open gradebook',
                onTap: () => open('/gradebook'),
              ),
              KpiTile(
                label: 'Fees due',
                value: Formatters.money(
                  students.fold<double>(0, (s, e) => s + e.feeDue),
                ),
                icon: AppIcons.fees,
                tone: AppColors.copper,
                hint: 'Open fees',
                onTap: () => open('/fees'),
              ),
              KpiTile(
                label: 'Homework',
                value:
                    '${repo.assignments().where((a) => a.program == students.first.program).length}',
                icon: AppIcons.assignments,
                hint: 'Open assignments',
                onTap: () => open('/assignments'),
              ),
            ],
      UserRole.accountant => [
        KpiTile(
          label: 'Collected',
          value: Formatters.money(_collected(repo)),
          icon: AppIcons.savings,
          tone: AppColors.sage,
          hint: 'Open fees',
          onTap: () => open('/fees'),
        ),
        KpiTile(
          label: 'Outstanding',
          value: Formatters.money(_feeDue(repo)),
          icon: AppIcons.pending,
          tone: AppColors.copper,
          hint: 'Open fees',
          onTap: () => open('/fees'),
        ),
        KpiTile(
          label: 'Overdue invoices',
          value:
              '${repo.invoices().where((i) => i.status == InvoiceStatus.overdue).length}',
          icon: AppIcons.warning,
          tone: AppColors.danger,
          hint: 'Open fees',
          onTap: () => open('/fees'),
        ),
        KpiTile(
          label: 'Payroll pending',
          value: '${repo.payroll().where((p) => p.status == 'Pending').length}',
          icon: AppIcons.hr,
          hint: 'Open payroll',
          onTap: () => open('/hr'),
        ),
      ],
      UserRole.librarian => [
        KpiTile(
          label: 'Titles',
          value: '${repo.books().length}',
          icon: AppIcons.library,
          hint: 'Open library',
          onTap: () => open('/library'),
        ),
        KpiTile(
          label: 'On loan',
          value: '${repo.loans().where((l) => !l.returned).length}',
          icon: AppIcons.outbound,
          tone: AppColors.copper,
          hint: 'Open library',
          onTap: () => open('/library'),
        ),
        KpiTile(
          label: 'Overdue',
          value:
              '${repo.loans().where((l) => !l.returned && l.dueOn.isBefore(DateTime.now())).length}',
          icon: AppIcons.timerOff,
          tone: AppColors.danger,
          hint: 'Open library',
          onTap: () => open('/library'),
        ),
        KpiTile(
          label: 'Available copies',
          value: '${repo.books().fold<int>(0, (s, b) => s + b.available)}',
          icon: AppIcons.inventory,
          tone: AppColors.sage,
          hint: 'Open library',
          onTap: () => open('/library'),
        ),
      ],
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final count =
            constraints.maxWidth > 1000
                ? 4
                : constraints.maxWidth > 640
                ? 2
                : 1;
        final width = (constraints.maxWidth - (count - 1) * 12) / count;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tile in tiles)
              SizedBox(width: width, height: 168, child: tile),
          ],
        );
      },
    );
  }

  double _avgAttendance(List<Student> students) {
    if (students.isEmpty) return 0;
    return students.fold<double>(0, (s, e) => s + e.attendancePct) /
        students.length;
  }

  double _feeDue(CampusRepository repo) =>
      repo.invoices().fold<double>(0, (s, i) => s + i.balance);

  double _collected(CampusRepository repo) =>
      repo.invoices().fold<double>(0, (s, i) => s + i.paid);
}

class _PrimaryPanel extends ConsumerWidget {
  const _PrimaryPanel({required this.role, required this.students});

  final UserRole role;
  final List<Student> students;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(campusRepositoryProvider);
    if (role == UserRole.admin || role == UserRole.accountant) {
      return AppCard(
        onTap: () => context.go('/fees'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Fee collection',
              subtitle: 'Paid versus outstanding this term',
              action: OutlinedButton(
                onPressed: () => context.go('/fees'),
                child: const Text('Open'),
              ),
            ),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const labels = ['Paid', 'Due', 'Overdue'];
                          final i = value.toInt();
                          if (i < 0 || i > 2) return const SizedBox.shrink();
                          return Text(labels[i]);
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    _bar(
                      0,
                      repo.invoices().fold<double>(0, (s, i) => s + i.paid),
                      AppColors.sage,
                    ),
                    _bar(
                      1,
                      repo
                          .invoices()
                          .where((i) => i.status != InvoiceStatus.overdue)
                          .fold<double>(0, (s, i) => s + i.balance),
                      AppColors.copper,
                    ),
                    _bar(
                      2,
                      repo
                          .invoices()
                          .where((i) => i.status == InvoiceStatus.overdue)
                          .fold<double>(0, (s, i) => s + i.balance),
                      AppColors.danger,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (role == UserRole.teacher) {
      final user = ref.watch(authProvider).user!;
      final slots =
          repo
              .timetable()
              .where(
                (s) =>
                    s.weekday == DateTime.now().weekday &&
                    s.teacher == user.name,
              )
              .toList();
      return AppCard(
        onTap: () => context.go('/timetable'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Today’s timetable',
              action: OutlinedButton(
                onPressed: () => context.go('/attendance'),
                child: const Text('Take attendance'),
              ),
            ),
            if (slots.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('No periods assigned for today.'),
              ),
            for (final slot in slots)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: StatusChip(label: slot.period, color: AppColors.navy),
                title: Text(slot.subject),
                subtitle: Text(
                  '${slot.start}–${slot.end} · ${slot.program} ${slot.section} · ${slot.room}',
                ),
                trailing: const Icon(AppIcons.chevron),
                onTap: () => context.go('/timetable'),
              ),
          ],
        ),
      );
    }

    if (students.isEmpty) {
      return const EmptyState(
        title: 'No linked student',
        message: 'Family records will appear here once a student is linked.',
        icon: AppIcons.students,
      );
    }
    final student = students.first;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: student.name, subtitle: student.classLabel),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.transport),
            title: Text(student.busRoute ?? 'No transport assigned'),
            subtitle: const Text('Morning route'),
            trailing: const Icon(AppIcons.chevron),
            onTap: () => context.go('/transport'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.assignments),
            title: const Text('Open assignments'),
            subtitle: Text(
              '${repo.assignments().where((a) => a.program == student.program && a.section == student.section).length} active',
            ),
            onTap: () => context.go('/assignments'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(AppIcons.fees),
            title: Text('Balance ${Formatters.money(student.feeDue)}'),
            onTap: () => context.go('/fees'),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y / 1000,
          color: color,
          width: 28,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.notices, required this.role});

  final List<Notice> notices;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Notices',
            action: OutlinedButton(
              onPressed: () => context.go('/notices'),
              child: const Text('All'),
            ),
          ),
          for (final notice in notices)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(notice.title),
              subtitle: Text(
                notice.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(AppIcons.chevron),
              onTap: () => context.go('/notices'),
            ),
          if (role == UserRole.admin)
            FilledButton.tonal(
              onPressed: () => context.go('/warnings'),
              child: const Text('Review early warnings'),
            ),
        ],
      ),
    );
  }
}
