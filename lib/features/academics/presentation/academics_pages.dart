import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/access/campus_access.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/models.dart';
import '../../../domain/repositories/campus_repository.dart';

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  String? _classLabel;

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final canMark =
        user.role == UserRole.teacher || user.role == UserRole.admin;
    final selectedId = ref.watch(selectedChildProvider);
    final family = CampusAccess.students(repo, user, childId: selectedId);
    final classes = CampusAccess.classLabels(repo, user);
    final selectedClass = _classLabel ?? _defaultClass(classes);
    final visible =
        canMark
            ? repo
                .students()
                .where((student) => student.classLabel == selectedClass)
                .toList()
            : family;

    final present =
        visible
            .where(
              (s) =>
                  _todayStatus(repo.attendance(), s.id) ==
                  AttendanceStatus.present,
            )
            .length;
    final late =
        visible
            .where(
              (s) =>
                  _todayStatus(repo.attendance(), s.id) ==
                  AttendanceStatus.late,
            )
            .length;
    final absent =
        visible
            .where(
              (s) =>
                  _todayStatus(repo.attendance(), s.id) ==
                  AttendanceStatus.absent,
            )
            .length;

    return PageScaffold(
      title: 'Attendance',
      subtitle:
          canMark
              ? 'Choose a class, then mark exceptions. Everyone starts as present.'
              : 'Daily presence, late marks, and leave history.',
      actions: [
        if (canMark && visible.isNotEmpty)
          FilledButton.tonal(
            onPressed: () {
              ref.read(campusTickProvider.notifier).mutate((r) {
                for (final student in visible) {
                  r.markAttendance(
                    studentId: student.id,
                    status: AttendanceStatus.present,
                    actor: user.name,
                  );
                }
              });
              showAppMessage(
                context,
                'Marked ${visible.length} students present.',
              );
            },
            child: const Text('Mark all present'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (canMark && classes.isNotEmpty) ...[
            FilterChips(
              options: classes,
              selected: selectedClass ?? classes.first,
              onSelected: (value) => setState(() => _classLabel = value),
            ),
            const SizedBox(height: 16),
            MetricStrip(
              items: [
                ('Present', '$present', AppColors.success),
                ('Late', '$late', AppColors.warning),
                ('Absent', '$absent', AppColors.danger),
                ('On roll', '${visible.length}', AppColors.navy),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (!canMark && visible.isEmpty)
            const EmptyState(
              title: 'No attendance record',
              message: 'Linked student attendance will appear here.',
              icon: AppIcons.attendance,
            ),
          if (!canMark && visible.isNotEmpty)
            _AttendanceCalendar(
              student: visible.first,
              records: repo.attendance(),
            ),
          if (canMark && visible.isEmpty)
            const EmptyState(
              title: 'No students in this class',
              message: 'Pick another class to take attendance.',
              icon: AppIcons.attendance,
            ),
          if (canMark)
            for (final student in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InitialsAvatar(name: student.name),
                      SizedBox(
                        width: 180,
                        child: Text('${student.rollNo}  ${student.name}'),
                      ),
                      for (final status in [
                        AttendanceStatus.present,
                        AttendanceStatus.late,
                        AttendanceStatus.absent,
                        AttendanceStatus.leave,
                      ])
                        ChoiceChip(
                          label: Text(status.shortLabel),
                          selected:
                              _todayStatus(repo.attendance(), student.id) ==
                              status,
                          onSelected: (_) {
                            if (_todayStatus(repo.attendance(), student.id) ==
                                status) {
                              return;
                            }
                            ref
                                .read(campusTickProvider.notifier)
                                .mutate(
                                  (r) => r.markAttendance(
                                    studentId: student.id,
                                    status: status,
                                    actor: user.name,
                                  ),
                                );
                            showAppMessage(
                              context,
                              '${student.name} marked ${status.label.toLowerCase()}.',
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  String? _defaultClass(List<String> classes) {
    if (classes.contains('Grade 10 · A')) return 'Grade 10 · A';
    return classes.isEmpty ? null : classes.first;
  }

  AttendanceStatus _todayStatus(
    List<AttendanceRecord> records,
    String studentId,
  ) {
    final now = DateTime.now();
    for (final record in records) {
      if (record.studentId == studentId &&
          record.date.year == now.year &&
          record.date.month == now.month &&
          record.date.day == now.day) {
        return record.status;
      }
    }
    return AttendanceStatus.present;
  }
}

class _AttendanceCalendar extends StatelessWidget {
  const _AttendanceCalendar({required this.student, required this.records});

  final Student student;
  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final mine =
        records.where((r) => r.studentId == student.id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final present =
        mine
            .where(
              (r) =>
                  r.status == AttendanceStatus.present ||
                  r.status == AttendanceStatus.late,
            )
            .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MetricStrip(
          items: [
            ('This term', '${student.attendancePct}%', AppColors.sage),
            ('Days recorded', '${mine.length}', AppColors.navy),
            ('Present or late', '$present', AppColors.success),
          ],
        ),
        const SizedBox(height: 16),
        if (mine.isEmpty)
          const EmptyState(
            title: 'No history yet',
            message:
                'Attendance entries will appear after the first marked day.',
            icon: AppIcons.attendance,
          )
        else
          for (final record in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title: Formatters.day(record.date),
                  subtitle: '${record.period} · ${record.subject}',
                  trailing: StatusChip(
                    label: record.status.label,
                    color:
                        record.status == AttendanceStatus.present
                            ? AppColors.success
                            : record.status == AttendanceStatus.late
                            ? AppColors.warning
                            : AppColors.danger,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class TimetablePage extends ConsumerStatefulWidget {
  const TimetablePage({super.key});

  @override
  ConsumerState<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends ConsumerState<TimetablePage> {
  String? _classLabel;

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final family = CampusAccess.students(repo, user, childId: selectedId);
    final canPick =
        user.role == UserRole.admin || user.role == UserRole.teacher;
    final classes = CampusAccess.classLabels(repo, user);
    final fallback =
        family.isEmpty
            ? (classes.isEmpty ? 'Grade 10 · A' : classes.first)
            : family.first.classLabel;
    final selectedClass =
        canPick
            ? (_classLabel ??
                (classes.contains('Grade 10 · A')
                    ? 'Grade 10 · A'
                    : (classes.isEmpty ? fallback : classes.first)))
            : fallback;
    final parts = selectedClass.split(' · ');
    final program = parts.first;
    final section = parts.length > 1 ? parts.last : '';
    final slots = CampusAccess.timetable(
      repo,
      program: program,
      section: section,
    );
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final today = DateTime.now().weekday;

    return PageScaffold(
      title: 'Timetable',
      subtitle: '$selectedClass · rooms, teachers, and periods.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (canPick && classes.isNotEmpty) ...[
            FilterChips(
              options: classes,
              selected: selectedClass,
              onSelected: (value) => setState(() => _classLabel = value),
            ),
            const SizedBox(height: 16),
          ],
          if (slots.isEmpty)
            const EmptyState(
              title: 'No timetable published',
              message: 'This class does not have periods on the current grid.',
              icon: AppIcons.timetable,
            )
          else
            for (var i = 0; i < days.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            days[i],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(width: 8),
                          if (today == i + 1)
                            const StatusChip(
                              label: 'Today',
                              color: AppColors.copper,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final slot in slots.where((s) => s.weekday == i + 1))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: StatusChip(
                            label: slot.period,
                            color:
                                _isCurrent(slot)
                                    ? AppColors.copper
                                    : AppColors.navy,
                          ),
                          title: Text(slot.subject),
                          subtitle: Text(
                            '${slot.start}–${slot.end} · ${slot.teacher} · ${slot.room}',
                          ),
                          trailing:
                              _isCurrent(slot)
                                  ? const StatusChip(
                                    label: 'Now',
                                    color: AppColors.copper,
                                  )
                                  : null,
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  bool _isCurrent(TimetableSlot slot) {
    final now = DateTime.now();
    if (slot.weekday != now.weekday) return false;
    final start = _minutes(slot.start);
    final end = _minutes(slot.end);
    final current = now.hour * 60 + now.minute;
    return current >= start && current <= end;
  }

  int _minutes(String value) {
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}

class CoursesPage extends ConsumerWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final registered =
        user.studentId == null
            ? <String>[]
            : repo.registeredCourses(user.studentId!);
    final student =
        user.studentId == null ? null : repo.findStudent(user.studentId!);
    final schoolStudent =
        student != null && student.program.startsWith('Grade');
    final courses = CampusAccess.courses(repo, user);
    final subjects =
        schoolStudent
            ? repo
                .timetable()
                .where(
                  (slot) =>
                      slot.program == student.program &&
                      slot.section == student.section,
                )
                .map((slot) => slot.subject)
                .toSet()
                .toList()
            : const <String>[];
    return PageScaffold(
      title: schoolStudent ? 'My subjects' : 'Courses & registration',
      subtitle:
          schoolStudent
              ? 'Subjects on the current ${student.classLabel} timetable.'
              : 'College electives with seats, credits, and prerequisites.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (schoolStudent) ...[
            if (subjects.isEmpty)
              const EmptyState(
                title: 'No subjects published',
                message: 'The class timetable will list subjects here.',
                icon: AppIcons.courses,
              ),
            for (final subject in subjects)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: RecordTile(
                    leading: const Icon(AppIcons.courses),
                    title: subject,
                    subtitle: student.classLabel,
                  ),
                ),
              ),
          ],
          if (!schoolStudent && user.studentId != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: MetricStrip(
                items: [
                  ('Registered', '${registered.length}', AppColors.navy),
                  (
                    'Credits selected',
                    '${courses.where((c) => registered.contains(c.id)).fold<int>(0, (s, c) => s + c.credits)}',
                    AppColors.sage,
                  ),
                ],
              ),
            ),
          if (!schoolStudent && courses.isEmpty)
            const EmptyState(
              title: 'No electives',
              message: 'College courses for this programme will appear here.',
              icon: AppIcons.courses,
            ),
          if (!schoolStudent)
            for (final course in courses)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: CardActionRow(
                    action:
                        user.role == UserRole.student
                            ? FilledButton(
                              onPressed:
                                  course.enrolled >= course.seats ||
                                          registered.contains(course.id)
                                      ? null
                                      : () {
                                        ref
                                            .read(campusTickProvider.notifier)
                                            .mutate(
                                              (r) => r.registerCourse(
                                                user.studentId!,
                                                course.id,
                                                user.name,
                                              ),
                                            );
                                        showAppMessage(
                                          context,
                                          'Registered for ${course.title}.',
                                        );
                                      },
                              child: Text(
                                registered.contains(course.id)
                                    ? 'Registered'
                                    : course.enrolled >= course.seats
                                    ? 'Full'
                                    : 'Register',
                              ),
                            )
                            : StatusChip(
                              label:
                                  course.enrolled >= course.seats
                                      ? 'Full'
                                      : '${course.seats - course.enrolled} seats left',
                              color:
                                  course.enrolled >= course.seats
                                      ? AppColors.danger
                                      : AppColors.sage,
                            ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.code} · ${course.title}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${course.program} · ${course.credits} credits · ${course.teacher}',
                        ),
                        Text(
                          'Prerequisite: ${course.prerequisite} · ${course.enrolled}/${course.seats} seats',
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

class AssignmentsPage extends ConsumerStatefulWidget {
  const AssignmentsPage({super.key});

  @override
  ConsumerState<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends ConsumerState<AssignmentsPage> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final family = CampusAccess.students(repo, user, childId: selectedId);
    final studentId =
        user.role == UserRole.student
            ? user.studentId
            : user.role == UserRole.parent && family.isNotEmpty
            ? family.first.id
            : null;
    final assignments =
        CampusAccess.assignments(repo, user, childId: selectedId).where((
          assignment,
        ) {
          final overdue =
              assignment.dueOn.isBefore(DateTime.now()) &&
              (studentId == null ||
                  !assignment.submittedBy.contains(studentId));
          return switch (_filter) {
            'Due' => assignment.dueOn.isAfter(DateTime.now()),
            'Overdue' => overdue,
            'Submitted' =>
              studentId != null && assignment.submittedBy.contains(studentId),
            _ => true,
          };
        }).toList();
    final canGrade =
        user.role == UserRole.teacher || user.role == UserRole.admin;

    return PageScaffold(
      title: 'Assignments',
      subtitle: 'Homework, submissions, and marks stay on the same record.',
      actions: [
        if (canGrade)
          FilledButton(
            onPressed: () => _createAssignment(context, user, repo),
            child: const Text('New assignment'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          FilterChips(
            options: const ['All', 'Due', 'Overdue', 'Submitted'],
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
          ),
          const SizedBox(height: 16),
          if (assignments.isEmpty)
            const EmptyState(
              title: 'No assignments',
              message: 'Nothing matches this filter for the selected class.',
              icon: AppIcons.assignments,
            ),
          for (final assignment in assignments)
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
                            assignment.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        StatusChip(
                          label:
                              assignment.dueOn.isBefore(DateTime.now())
                                  ? 'Closed'
                                  : 'Open',
                          color:
                              assignment.dueOn.isBefore(DateTime.now())
                                  ? AppColors.warning
                                  : AppColors.sage,
                        ),
                      ],
                    ),
                    Text(
                      '${assignment.subject} · ${assignment.program} ${assignment.section} · due ${Formatters.date(assignment.dueOn)}',
                    ),
                    const SizedBox(height: 6),
                    Text(assignment.description),
                    if (studentId != null &&
                        assignment.marks[studentId] != null) ...[
                      const SizedBox(height: 8),
                      StatusChip(
                        label:
                            'Marked ${assignment.marks[studentId]}/${assignment.maxMarks}',
                        color: AppColors.navy,
                      ),
                    ],
                    const SizedBox(height: 10),
                    if (user.role == UserRole.student)
                      FilledButton(
                        onPressed:
                            assignment.submittedBy.contains(user.studentId)
                                ? null
                                : () {
                                  ref
                                      .read(campusTickProvider.notifier)
                                      .mutate(
                                        (r) => r.submitAssignment(
                                          assignment.id,
                                          user.studentId!,
                                          user.name,
                                        ),
                                      );
                                  showAppMessage(
                                    context,
                                    'Submitted ${assignment.title}.',
                                  );
                                },
                        child: Text(
                          assignment.submittedBy.contains(user.studentId)
                              ? 'Submitted'
                              : 'Submit work',
                        ),
                      ),
                    if (canGrade) ...[
                      Text(
                        '${assignment.submittedBy.length} submission(s) · max ${assignment.maxMarks}',
                      ),
                      const SizedBox(height: 8),
                      for (final submittedId in assignment.submittedBy)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: RecordTile(
                            title: repo.studentById(submittedId).name,
                            subtitle:
                                assignment.marks[submittedId] == null
                                    ? 'Awaiting marks'
                                    : 'Scored ${assignment.marks[submittedId]}/${assignment.maxMarks}',
                            trailing: SizedBox(
                              width: 88,
                              child: TextFormField(
                                initialValue:
                                    assignment.marks[submittedId]?.toString() ??
                                    '',
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Marks',
                                ),
                                onFieldSubmitted: (value) {
                                  final marks = int.tryParse(value);
                                  if (marks == null) return;
                                  ref
                                      .read(campusTickProvider.notifier)
                                      .mutate(
                                        (r) => r.gradeAssignment(
                                          assignment.id,
                                          submittedId,
                                          marks,
                                          user.name,
                                        ),
                                      );
                                  showAppMessage(
                                    context,
                                    'Saved marks for ${repo.studentById(submittedId).name}.',
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _createAssignment(
    BuildContext context,
    AppUser user,
    CampusRepository repo,
  ) async {
    final title = TextEditingController();
    final subject = TextEditingController(text: 'Mathematics');
    final description = TextEditingController();
    final classes = CampusAccess.classLabels(repo, user);
    var classLabel =
        classes.contains('Grade 10 · A')
            ? 'Grade 10 · A'
            : (classes.isEmpty ? 'Grade 10 · A' : classes.first);
    var dueOn = DateTime.now().add(const Duration(days: 3));
    final saved = await showDialog<bool>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('New assignment'),
                  content: SizedBox(
                    width: 420,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: title,
                          decoration: const InputDecoration(labelText: 'Title'),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: subject,
                          decoration: const InputDecoration(
                            labelText: 'Subject',
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: classLabel,
                          items: [
                            for (final label in classes)
                              DropdownMenuItem(
                                value: label,
                                child: Text(label),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => classLabel = value);
                            }
                          },
                          decoration: const InputDecoration(labelText: 'Class'),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: description,
                          decoration: const InputDecoration(
                            labelText: 'Instructions',
                          ),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: dueOn,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 120),
                                ),
                              );
                              if (picked != null) {
                                setDialogState(() => dueOn = picked);
                              }
                            },
                            child: Text('Due ${Formatters.date(dueOn)}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Publish'),
                    ),
                  ],
                ),
          ),
    );
    if (saved != true || title.text.trim().isEmpty) {
      title.dispose();
      subject.dispose();
      description.dispose();
      return;
    }
    final parts = classLabel.split(' · ');
    ref
        .read(campusTickProvider.notifier)
        .mutate(
          (r) => r.addAssignment(
            title: title.text.trim(),
            subject:
                subject.text.trim().isEmpty ? 'General' : subject.text.trim(),
            program: parts.first,
            section: parts.length > 1 ? parts.last : 'A',
            dueOn: dueOn,
            maxMarks: 20,
            description:
                description.text.trim().isEmpty
                    ? 'Complete the assigned work.'
                    : description.text.trim(),
            actor: user.name,
          ),
        );
    title.dispose();
    subject.dispose();
    description.dispose();
    if (context.mounted) showAppMessage(context, 'Assignment published.');
  }
}

class GradebookPage extends ConsumerStatefulWidget {
  const GradebookPage({super.key});

  @override
  ConsumerState<GradebookPage> createState() => _GradebookPageState();
}

class _GradebookPageState extends ConsumerState<GradebookPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final canEdit =
        user.role == UserRole.teacher || user.role == UserRole.admin;
    final selectedId = ref.watch(selectedChildProvider);
    final grades =
        CampusAccess.grades(repo, user, childId: selectedId).where((grade) {
          final student = repo.findStudent(grade.studentId);
          if (student == null) return false;
          final q = _query.toLowerCase();
          return student.name.toLowerCase().contains(q) ||
              grade.subject.toLowerCase().contains(q);
        }).toList();
    final grouped = <String, List<GradeEntry>>{};
    for (final grade in grades) {
      grouped.putIfAbsent(grade.studentId, () => []).add(grade);
    }

    return PageScaffold(
      title: 'Gradebook',
      subtitle:
          canEdit
              ? 'Enter marks, then publish to families.'
              : 'Published results only.',
      actions: [
        if (canEdit)
          FilledButton(
            onPressed: () {
              ref
                  .read(campusTickProvider.notifier)
                  .mutate((r) => r.publishGrades(user.name));
              showAppMessage(
                context,
                'Gradebook published to students and families.',
              );
            },
            child: const Text('Publish'),
          ),
        if (!canEdit && grouped.isNotEmpty)
          FilledButton.tonal(
            onPressed: () => _showReportCard(context, repo, grouped),
            child: const Text('Report card'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          SearchField(
            hint: 'Search student or subject',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 16),
          if (grouped.isEmpty)
            const EmptyState(
              title: 'No grades to show',
              message:
                  'Published results will appear here after teachers release them.',
              icon: AppIcons.gradebook,
            ),
          for (final entry in grouped.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RecordTile(
                      leading: InitialsAvatar(
                        name: repo.studentById(entry.key).name,
                      ),
                      title: repo.studentById(entry.key).name,
                      subtitle: repo.studentById(entry.key).classLabel,
                      trailing: StatusChip(
                        label: '${_average(entry.value).toStringAsFixed(0)}%',
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final grade in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 220,
                              child: Text(
                                '${grade.subject} · ${grade.assessment}',
                              ),
                            ),
                            if (canEdit)
                              SizedBox(
                                width: 80,
                                child: TextFormField(
                                  initialValue: grade.marks.toStringAsFixed(0),
                                  keyboardType: TextInputType.number,
                                  onFieldSubmitted: (value) {
                                    final marks = double.tryParse(value);
                                    if (marks == null) return;
                                    ref
                                        .read(campusTickProvider.notifier)
                                        .mutate(
                                          (r) => r.updateGrade(
                                            grade.id,
                                            marks,
                                            user.name,
                                          ),
                                        );
                                    showAppMessage(
                                      context,
                                      'Updated ${grade.assessment} marks.',
                                    );
                                  },
                                ),
                              )
                            else
                              Text('${grade.marks}/${grade.maxMarks}'),
                            StatusChip(
                              label: grade.published ? 'Published' : 'Draft',
                              color:
                                  grade.published
                                      ? AppColors.success
                                      : AppColors.warning,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _average(List<GradeEntry> grades) {
    if (grades.isEmpty) return 0;
    final total = grades.fold<double>(
      0,
      (sum, grade) => sum + (grade.marks / grade.maxMarks) * 100,
    );
    return total / grades.length;
  }

  Future<void> _showReportCard(
    BuildContext context,
    CampusRepository repo,
    Map<String, List<GradeEntry>> grouped,
  ) {
    final student = repo.studentById(grouped.keys.first);
    final grades = grouped[student.id] ?? const <GradeEntry>[];
    return showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Report card'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${student.admissionNo} · ${student.classLabel}'),
                  Text(
                    'GPA ${student.gpa.toStringAsFixed(1)} · Attendance ${student.attendancePct}%',
                  ),
                  const SizedBox(height: 12),
                  for (final grade in grades)
                    Text(
                      '${grade.subject} · ${grade.assessment}: ${grade.marks}/${grade.maxMarks}',
                    ),
                  const SizedBox(height: 8),
                  Text('Average ${_average(grades).toStringAsFixed(0)}%'),
                ],
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
    );
  }
}

class ExamsPage extends ConsumerWidget {
  const ExamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final exams = CampusAccess.exams(repo, user, childId: selectedId)
      ..sort((a, b) => a.date.compareTo(b.date));
    final profileId = CampusAccess.profileStudentId(
      repo,
      user,
      childId: selectedId,
    );
    final student = profileId == null ? null : repo.findStudent(profileId);
    return PageScaffold(
      title: 'Examinations',
      subtitle: 'Upcoming papers, rooms, and duration.',
      actions: [
        if (student != null && exams.isNotEmpty)
          FilledButton.tonal(
            onPressed: () => _showHallTicket(context, student, exams),
            child: const Text('Hall ticket'),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (exams.isEmpty)
            const EmptyState(
              title: 'No exams scheduled',
              message: 'Published papers for this programme will appear here.',
              icon: AppIcons.exams,
            ),
          for (final exam in exams)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: RecordTile(
                  leading: const Icon(AppIcons.exams),
                  title: '${exam.title} · ${exam.subject}',
                  subtitle:
                      '${exam.program} · ${Formatters.date(exam.date)} · ${exam.room} · ${exam.durationMins} min',
                  trailing: StatusChip(
                    label:
                        exam.date.isBefore(DateTime.now())
                            ? 'Done'
                            : 'Upcoming',
                    color:
                        exam.date.isBefore(DateTime.now())
                            ? AppColors.muted
                            : AppColors.navy,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showHallTicket(
    BuildContext context,
    Student student,
    List<Exam> exams,
  ) {
    return showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hall ticket'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${student.admissionNo} · ${student.classLabel}'),
                  const SizedBox(height: 12),
                  for (final exam in exams)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${exam.subject} · ${Formatters.date(exam.date)} · ${exam.room} · ${exam.durationMins} min',
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ],
          ),
    );
  }
}
