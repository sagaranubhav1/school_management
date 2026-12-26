import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/csv_export.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/campus_store.dart';
import '../../../domain/entities/enums.dart';

class InventoryPage extends ConsumerWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final items = ref.read(campusRepositoryProvider).inventory();
    final low = items.where((item) => item.quantity <= item.reorderAt).length;
    return PageScaffold(
      title: 'Inventory',
      subtitle: 'Stock levels and reorder thresholds.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              ('Items', '${items.length}', AppColors.navy),
              ('Need reorder', '$low', AppColors.danger),
            ],
          ),
          const SizedBox(height: 16),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title: item.name,
                  subtitle:
                      '${item.category} · ${item.location} · reorder at ${item.reorderAt}',
                  trailing: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusChip(
                        label: '${item.quantity} in stock',
                        color:
                            item.quantity <= item.reorderAt
                                ? AppColors.danger
                                : AppColors.success,
                      ),
                      if (user.role == UserRole.admin)
                        OutlinedButton(
                          onPressed: () {
                            ref
                                .read(campusTickProvider.notifier)
                                .mutate(
                                  (r) =>
                                      r.adjustInventory(item.id, 10, user.name),
                                );
                            showAppMessage(context, 'Restocked ${item.name}.');
                          },
                          child: const Text('Restock +10'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class VisitorsPage extends ConsumerStatefulWidget {
  const VisitorsPage({super.key});

  @override
  ConsumerState<VisitorsPage> createState() => _VisitorsPageState();
}

class _VisitorsPageState extends ConsumerState<VisitorsPage> {
  final _name = TextEditingController();
  final _purpose = TextEditingController();
  final _host = TextEditingController(text: 'Front Office');

  @override
  void dispose() {
    _name.dispose();
    _purpose.dispose();
    _host.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final visitors = ref.read(campusRepositoryProvider).visitors();
    final onCampus =
        visitors.where((visitor) => visitor.outTime == null).length;
    return PageScaffold(
      title: 'Gate management',
      subtitle: 'Visitor check-in, host, and exit time.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              ('On campus', '$onCampus', AppColors.copper),
              ('Logged today', '${visitors.length}', AppColors.navy),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Visitor name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _purpose,
                  decoration: const InputDecoration(labelText: 'Purpose'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _host,
                  decoration: const InputDecoration(labelText: 'Host'),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: () {
                      if (_name.text.trim().isEmpty) return;
                      ref
                          .read(campusTickProvider.notifier)
                          .mutate(
                            (r) => r.checkInVisitor(
                              _name.text.trim(),
                              _purpose.text.trim(),
                              _host.text.trim().isEmpty
                                  ? user.name
                                  : _host.text.trim(),
                              user.name,
                            ),
                          );
                      showAppMessage(
                        context,
                        '${_name.text.trim()} checked in.',
                      );
                      _name.clear();
                      _purpose.clear();
                    },
                    child: const Text('Check in'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final visitor in visitors)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(visitor.name),
                  subtitle: Text(
                    '${visitor.purpose} · host ${visitor.host} · in ${Formatters.time(visitor.inTime)}',
                  ),
                  trailing:
                      visitor.outTime == null
                          ? OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (r) => r.checkOutVisitor(
                                      visitor.id,
                                      user.name,
                                    ),
                                  );
                              showAppMessage(
                                context,
                                '${visitor.name} checked out.',
                              );
                            },
                            child: const Text('Check out'),
                          )
                          : Text('Out ${Formatters.time(visitor.outTime!)}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HrPage extends ConsumerWidget {
  const HrPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final pending =
        repo.payroll().where((record) => record.status == 'Pending').length;
    return PageScaffold(
      title: 'HR & payroll',
      subtitle: 'Staff contracts snapshot and monthly payslips.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              ('Payslips', '${repo.payroll().length}', AppColors.navy),
              ('Pending', '$pending', AppColors.warning),
            ],
          ),
          const SizedBox(height: 16),
          for (final record in repo.payroll())
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title:
                      repo
                          .staff()
                          .firstWhere((s) => s.id == record.staffId)
                          .name,
                  subtitle:
                      '${record.month} · gross ${Formatters.money(record.gross)} · net ${Formatters.money(record.net)}',
                  trailing:
                      record.status == 'Pending'
                          ? FilledButton(
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (r) =>
                                        r.processPayroll(record.id, user.name),
                                  );
                              showAppMessage(context, 'Payroll processed.');
                            },
                            child: const Text('Process'),
                          )
                          : StatusChip(
                            label: record.status,
                            color: AppColors.sage,
                          ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PlacementsPage extends ConsumerWidget {
  const PlacementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final placements = ref.read(campusRepositoryProvider).placements();
    return PageScaffold(
      title: 'Placements & internships',
      subtitle: 'Campus drives for college programmes.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in placements)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: CardActionRow(
                  action:
                      user.role == UserRole.student
                          ? FilledButton(
                            onPressed:
                                item.status == 'Closed' ||
                                        ref
                                            .read(campusRepositoryProvider)
                                            .hasAppliedPlacement(
                                              item.id,
                                              user.name,
                                            )
                                    ? null
                                    : () {
                                      ref
                                          .read(campusTickProvider.notifier)
                                          .mutate(
                                            (r) => r.applyPlacement(
                                              item.id,
                                              user.name,
                                            ),
                                          );
                                      showAppMessage(
                                        context,
                                        'Applied to ${item.company}.',
                                      );
                                    },
                            child: Text(
                              item.status == 'Closed'
                                  ? 'Closed'
                                  : ref
                                      .read(campusRepositoryProvider)
                                      .hasAppliedPlacement(item.id, user.name)
                                  ? 'Applied'
                                  : 'Apply',
                            ),
                          )
                          : StatusChip(
                            label: item.status,
                            color: AppColors.sage,
                          ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.company} · ${item.role}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${item.packageLpa} LPA · ${item.applicants} applicants',
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AlumniPage extends ConsumerStatefulWidget {
  const AlumniPage({super.key});

  @override
  ConsumerState<AlumniPage> createState() => _AlumniPageState();
}

class _AlumniPageState extends ConsumerState<AlumniPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final alumni =
        ref.read(campusRepositoryProvider).alumni().where((person) {
          final q = _query.toLowerCase();
          return person.name.toLowerCase().contains(q) ||
              person.program.toLowerCase().contains(q) ||
              person.city.toLowerCase().contains(q);
        }).toList();
    return PageScaffold(
      title: 'Alumni',
      subtitle: 'Graduates keep a lasting campus record.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: 'Search alumni, programme, or city',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          if (alumni.isEmpty)
            const EmptyState(
              title: 'No alumni found',
              message: 'Try another name, programme, or city.',
              icon: AppIcons.alumni,
            ),
          for (final person in alumni)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: InitialsAvatar(name: person.name),
                  title: Text(person.name),
                  subtitle: Text(
                    '${person.program} · ${person.batch} · ${person.currentRole} · ${person.city}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class WarningsPage extends ConsumerStatefulWidget {
  const WarningsPage({super.key});

  @override
  ConsumerState<WarningsPage> createState() => _WarningsPageState();
}

class _WarningsPageState extends ConsumerState<WarningsPage> {
  String _level = 'All';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final repo = ref.read(campusRepositoryProvider);
    final warnings =
        repo.warnings().where((warning) {
          return _level == 'All' || warning.level.label == _level;
        }).toList();
    return PageScaffold(
      title: 'Early warning',
      subtitle:
          'Rule-based risk scores from attendance, GPA, fees, and missing work.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              (
                'High',
                '${repo.warnings().where((w) => w.level == RiskLevel.high).length}',
                AppColors.danger,
              ),
              (
                'Medium',
                '${repo.warnings().where((w) => w.level == RiskLevel.medium).length}',
                AppColors.warning,
              ),
              (
                'Low',
                '${repo.warnings().where((w) => w.level == RiskLevel.low).length}',
                AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilterChips(
            options: const ['All', 'High', 'Medium', 'Low'],
            selected: _level,
            onSelected: (value) => setState(() => _level = value),
          ),
          const SizedBox(height: 16),
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                onTap: () => context.go('/students/${warning.studentId}'),
                child: RecordTile(
                  leading: InitialsAvatar(
                    name: repo.studentById(warning.studentId).name,
                  ),
                  title: repo.studentById(warning.studentId).name,
                  subtitle: warning.reasons.join(' · '),
                  trailing: StatusChip(
                    label: '${warning.score} · ${warning.level.label}',
                    color:
                        warning.level == RiskLevel.high
                            ? AppColors.danger
                            : warning.level == RiskLevel.medium
                            ? AppColors.warning
                            : AppColors.success,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final repo = ref.read(campusRepositoryProvider);
    final collected = repo.invoices().fold<double>(0, (s, i) => s + i.paid);
    final due = repo.invoices().fold<double>(0, (s, i) => s + i.balance);
    final avgAttendance =
        repo.students().fold<double>(0, (s, e) => s + e.attendancePct) /
        repo.students().length;
    return PageScaffold(
      title: 'Reports',
      subtitle: 'Leadership snapshot for academics and finance.',
      actions: [
        FilledButton.tonal(
          onPressed: () async {
            final csv = [
              'metric,value',
              'students,${repo.students().length}',
              'average_attendance,${avgAttendance.toStringAsFixed(1)}',
              'fees_collected,${collected.toStringAsFixed(0)}',
              'fees_outstanding,${due.toStringAsFixed(0)}',
              'open_admissions,${repo.admissions().length}',
              'library_loans,${repo.loans().where((l) => !l.returned).length}',
            ].join('\n');
            try {
              final result = await exportCsvFile(
                filename: 'campus-snapshot.csv',
                csv: csv,
              );
              if (!context.mounted) return;
              showAppMessage(context, result.message);
            } catch (_) {
              if (!context.mounted) return;
              showAppMessage(context, 'Could not export the campus snapshot.');
            }
          },
          child: const Text('Export CSV'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              ('Students', '${repo.students().length}', AppColors.navy),
              (
                'Attendance',
                '${avgAttendance.toStringAsFixed(1)}%',
                AppColors.sage,
              ),
              ('Collected', Formatters.money(collected), AppColors.copper),
              ('Outstanding', Formatters.money(due), AppColors.danger),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Fee collection',
                  subtitle: 'Paid versus outstanding this term',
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
                              const labels = ['Paid', 'Due'];
                              final i = value.toInt();
                              if (i < 0 || i > 1) {
                                return const SizedBox.shrink();
                              }
                              return Text(labels[i]);
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        BarChartGroupData(
                          x: 0,
                          barRods: [
                            BarChartRodData(
                              toY: collected / 1000,
                              color: AppColors.sage,
                              width: 28,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 1,
                          barRods: [
                            BarChartRodData(
                              toY: due / 1000,
                              color: AppColors.copper,
                              width: 28,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Campus snapshot'),
                Text('Open admissions: ${repo.admissions().length}'),
                Text(
                  'Library loans: ${repo.loans().where((l) => !l.returned).length}',
                ),
                Text(
                  'Pending leave: ${repo.leaves().where((l) => l.status == LeaveStatus.pending).length}',
                ),
                Text(
                  'High-risk students: ${repo.warnings().where((w) => w.level == RiskLevel.high).length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Audit trail'),
                for (final entry in repo.audit().take(12))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.action),
                    subtitle: Text(
                      '${entry.actor} · ${Formatters.time(entry.at)}',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user!;
    final dark = ref.watch(darkModeProvider);
    return PageScaffold(
      title: 'Settings',
      subtitle: 'Profile, appearance, and session.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: InitialsAvatar(name: user.name),
                  title: Text(user.name),
                  subtitle: Text(
                    '${user.email} · ${user.role.label} · ${user.title}',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark mode'),
                  value: dark,
                  onChanged:
                      (_) => ref.read(darkModeProvider.notifier).toggle(),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(AppIcons.today),
                  title: Text('Campus'),
                  subtitle: Text(
                    '${CampusStore.institution} · ${CampusStore.academicYear}',
                  ),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Workspace'),
                  subtitle: Text(
                    'Role-based access · one student record · Clean Architecture',
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonal(
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                    },
                    child: const Text('Sign out'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
