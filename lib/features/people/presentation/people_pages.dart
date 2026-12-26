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

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  String _query = '';
  String _classLabel = 'All';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final classes = ['All', ...CampusAccess.classLabels(repo, user)];
    final students =
        repo.studentsFor(user).where((s) {
          final q = _query.toLowerCase();
          final matchesQuery =
              s.name.toLowerCase().contains(q) ||
              s.admissionNo.toLowerCase().contains(q) ||
              s.program.toLowerCase().contains(q);
          final matchesClass =
              _classLabel == 'All' || s.classLabel == _classLabel;
          return matchesQuery && matchesClass;
        }).toList();

    return PageScaffold(
      title: 'Students',
      subtitle: 'One record for identity, academics, fees, and wellbeing.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: 'Search name, admission number, or programme',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          FilterChips(
            options: classes,
            selected: _classLabel,
            onSelected: (value) => setState(() => _classLabel = value),
          ),
          const SizedBox(height: 16),
          MetricStrip(
            items: [
              ('Showing', '${students.length}', AppColors.navy),
              (
                'Below 85% attendance',
                '${students.where((s) => s.attendancePct < 85).length}',
                AppColors.danger,
              ),
              (
                'Fees due',
                '${students.where((s) => s.feeDue > 0).length}',
                AppColors.copper,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (students.isEmpty)
            const EmptyState(
              title: 'No students found',
              message: 'Try another name, admission number, or class.',
              icon: AppIcons.students,
            ),
          for (final student in students)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => context.go('/students/${student.id}'),
                child: Row(
                  children: [
                    InitialsAvatar(name: student.name),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${student.admissionNo} · ${student.classLabel} · Roll ${student.rollNo}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    StatusChip(
                      label: '${student.attendancePct}%',
                      color:
                          student.attendancePct < 85
                              ? AppColors.danger
                              : AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StudentDetailPage extends ConsumerStatefulWidget {
  const StudentDetailPage({super.key, required this.studentId});

  final String studentId;

  @override
  ConsumerState<StudentDetailPage> createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends ConsumerState<StudentDetailPage> {
  String _tab = 'Overview';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final student = repo.findStudent(widget.studentId);
    final familyView =
        user.role == UserRole.student || user.role == UserRole.parent;
    if (student == null ||
        !CampusAccess.canOpenStudent(repo, user, widget.studentId)) {
      return PageScaffold(
        title: 'Student',
        actions: [
          OutlinedButton(
            onPressed: () => context.go(familyView ? '/' : '/students'),
            child: const Text('Back'),
          ),
        ],
        child: const EmptyState(
          title: 'Record unavailable',
          message: 'This student is not on your campus list.',
          icon: AppIcons.students,
        ),
      );
    }

    final grades =
        repo
            .grades()
            .where(
              (g) =>
                  g.studentId == student.id &&
                  (g.published ||
                      user.role == UserRole.admin ||
                      user.role == UserRole.teacher),
            )
            .toList();
    final health =
        repo.health().where((h) => h.studentId == student.id).toList();
    final attendance =
        repo.attendance().where((r) => r.studentId == student.id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final invoices =
        repo.invoices().where((i) => i.studentId == student.id).toList();
    final incidents =
        repo.incidents().where((i) => i.studentId == student.id).toList();
    final sensitive = CampusAccess.canSeeSensitiveRecord(user);
    final tabs = [
      'Overview',
      'Academics',
      'Attendance',
      if (user.role != UserRole.librarian) 'Fees',
      if (sensitive) 'Wellbeing',
    ];

    return PageScaffold(
      title: student.name,
      subtitle: '${student.admissionNo} · ${student.classLabel}',
      actions: [
        if (!familyView)
          OutlinedButton(
            onPressed: () => context.go('/students'),
            child: const Text('Back'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilterChips(
            options: tabs,
            selected: tabs.contains(_tab) ? _tab : 'Overview',
            onSelected: (value) => setState(() => _tab = value),
          ),
          const SizedBox(height: 16),
          if (_tab == 'Overview') ...[
            AppCard(
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _Info('Guardian', student.guardianName),
                  _Info('Phone', student.guardianPhone),
                  _Info('House', student.house),
                  _Info('Blood group', student.bloodGroup),
                  _Info('GPA', student.gpa.toStringAsFixed(1)),
                  _Info('Attendance', '${student.attendancePct}%'),
                  if (user.role != UserRole.librarian)
                    _Info('Fees due', Formatters.money(student.feeDue)),
                  _Info('Transport', student.busRoute ?? '—'),
                  _Info('Hostel', student.hostelRoom ?? 'Day scholar'),
                  if (student.creditsRequired > 0)
                    _Info(
                      'Credits',
                      '${student.creditsEarned}/${student.creditsRequired}',
                    ),
                ],
              ),
            ),
            if (sensitive && student.medicalAlert.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.health, color: AppColors.danger),
                  title: const Text('Medical alert'),
                  subtitle: Text(student.medicalAlert),
                ),
              ),
            ],
          ],
          if (_tab == 'Academics')
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Assessments'),
                  if (grades.isEmpty) const Text('No grades recorded yet.'),
                  for (final grade in grades)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${grade.subject} · ${grade.assessment}'),
                      trailing: Text('${grade.marks}/${grade.maxMarks}'),
                    ),
                ],
              ),
            ),
          if (_tab == 'Attendance')
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Recent attendance',
                    subtitle: '${student.attendancePct}% this term',
                  ),
                  for (final record in attendance.take(10))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(Formatters.day(record.date)),
                      trailing: StatusChip(
                        label: record.status.label,
                        color:
                            record.status == AttendanceStatus.present
                                ? AppColors.success
                                : AppColors.warning,
                      ),
                    ),
                ],
              ),
            ),
          if (_tab == 'Fees')
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Invoices'),
                  if (invoices.isEmpty)
                    const Text('No invoices on this record.'),
                  for (final invoice in invoices)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(invoice.title),
                      subtitle: Text(
                        'Balance ${Formatters.money(invoice.balance)} · due ${Formatters.date(invoice.dueOn)}',
                      ),
                      trailing: StatusChip(
                        label: invoice.status.label,
                        color: AppColors.navy,
                      ),
                    ),
                ],
              ),
            ),
          if (_tab == 'Wellbeing') ...[
            if (health.isNotEmpty)
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Health notes'),
                    Text(health.first.nurseNote),
                    const SizedBox(height: 8),
                    Text('Allergies: ${health.first.allergies}'),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'Behaviour'),
                  if (incidents.isEmpty) const Text('No incidents recorded.'),
                  for (final incident in incidents)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(incident.category),
                      subtitle: Text(incident.note),
                      trailing: Text(
                        '${incident.points > 0 ? '+' : ''}${incident.points}',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final studentId = CampusAccess.profileStudentId(
      repo,
      user,
      childId: selectedId,
    );
    if (studentId == null) {
      return const PageScaffold(
        title: 'My profile',
        child: EmptyState(
          title: 'No linked student',
          message:
              'A student record will appear here once it is linked to this account.',
          icon: AppIcons.students,
        ),
      );
    }
    return Column(
      children: [
        if (user.role == UserRole.parent)
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: ChildSwitcher(),
          ),
        Expanded(child: StudentDetailPage(studentId: studentId)),
      ],
    );
  }
}

class StaffPage extends ConsumerStatefulWidget {
  const StaffPage({super.key});

  @override
  ConsumerState<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends ConsumerState<StaffPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final staff =
        ref.read(campusRepositoryProvider).staff().where((member) {
          final q = _query.toLowerCase();
          return member.name.toLowerCase().contains(q) ||
              member.department.toLowerCase().contains(q) ||
              member.role.toLowerCase().contains(q);
        }).toList();
    return PageScaffold(
      title: 'Staff',
      subtitle: 'Faculty workload, departments, and contact records.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            hint: 'Search staff, role, or department',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          if (staff.isEmpty)
            const EmptyState(
              title: 'No staff found',
              message: 'Try another name or department.',
              icon: AppIcons.staff,
            ),
          for (final member in staff)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: RecordTile(
                  leading: InitialsAvatar(
                    name: member.name,
                    color: AppColors.sage,
                  ),
                  title: member.name,
                  subtitle:
                      '${member.role} · ${member.department} · ${member.workloadHours}h / week',
                  trailing: Text(
                    member.subjects.isEmpty
                        ? member.phone
                        : member.subjects.join(', '),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AdmissionsPage extends ConsumerStatefulWidget {
  const AdmissionsPage({super.key});

  @override
  ConsumerState<AdmissionsPage> createState() => _AdmissionsPageState();
}

class _AdmissionsPageState extends ConsumerState<AdmissionsPage> {
  String _status = 'All';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final apps =
        ref.read(campusRepositoryProvider).admissions().where((app) {
          return _status == 'All' || app.status.label == _status;
        }).toList();
    final pipeline = [
      'All',
      ...AdmissionStatus.values.map((status) => status.label),
    ];
    return PageScaffold(
      title: 'Admissions',
      subtitle: 'Enquiry to enrolment on one pipeline.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricStrip(
            items: [
              for (final status in [
                AdmissionStatus.enquiry,
                AdmissionStatus.interview,
                AdmissionStatus.offered,
                AdmissionStatus.waitlisted,
              ])
                (
                  status.label,
                  '${ref.read(campusRepositoryProvider).admissions().where((app) => app.status == status).length}',
                  AppColors.navy,
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilterChips(
            options: pipeline,
            selected: _status,
            onSelected: (value) => setState(() => _status = value),
          ),
          const SizedBox(height: 16),
          if (apps.isEmpty)
            const EmptyState(
              title: 'No applications',
              message: 'Nothing is sitting in this stage of the pipeline.',
              icon: AppIcons.admissions,
            ),
          for (final app in apps)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            app.applicantName,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        StatusChip(
                          label: app.status.label,
                          color: AppColors.navy,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${app.program} · ${app.guardianName} · ${app.phone}'),
                    Text(
                      'Score ${app.score} · applied ${Formatters.date(app.appliedOn)}',
                    ),
                    Text(
                      app.notes,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final status in AdmissionStatus.values)
                          ActionChip(
                            label: Text(status.label),
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (repo) => repo.updateAdmission(
                                      app.id,
                                      status,
                                      user.name,
                                    ),
                                  );
                              showAppMessage(
                                context,
                                '${app.applicantName} moved to ${status.label}.',
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
