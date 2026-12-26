import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/access/campus_access.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/enums.dart';

class BehaviorPage extends ConsumerStatefulWidget {
  const BehaviorPage({super.key});

  @override
  ConsumerState<BehaviorPage> createState() => _BehaviorPageState();
}

class _BehaviorPageState extends ConsumerState<BehaviorPage> {
  String? _studentId;
  final _note = TextEditingController();
  String _category = 'Peer mentoring';
  int _points = 3;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final incidents = CampusAccess.incidents(repo, user, childId: selectedId);
    final canLog = user.role == UserRole.admin || user.role == UserRole.teacher;
    final students = repo.studentsFor(user);
    _studentId ??= students.isEmpty ? null : students.first.id;

    return PageScaffold(
      title: 'Behaviour',
      subtitle: 'Positive points and incidents on the student record.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (canLog && students.isNotEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: _studentId,
                    items: [
                      for (final student in students)
                        DropdownMenuItem(
                          value: student.id,
                          child: Text(student.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _studentId = value),
                    decoration: const InputDecoration(labelText: 'Student'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _category,
                    items: const [
                      DropdownMenuItem(
                        value: 'Peer mentoring',
                        child: Text('Peer mentoring'),
                      ),
                      DropdownMenuItem(
                        value: 'House contribution',
                        child: Text('House contribution'),
                      ),
                      DropdownMenuItem(
                        value: 'Late to class',
                        child: Text('Late to class'),
                      ),
                      DropdownMenuItem(
                        value: 'Uniform',
                        child: Text('Uniform'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _category = value;
                        _points =
                            value == 'Late to class' || value == 'Uniform'
                                ? -2
                                : 3;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _note,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      onPressed: () {
                        if (_studentId == null || _note.text.trim().isEmpty) {
                          return;
                        }
                        ref
                            .read(campusTickProvider.notifier)
                            .mutate(
                              (r) => r.addIncident(
                                studentId: _studentId!,
                                category: _category,
                                points: _points,
                                note: _note.text.trim(),
                                actor: user.name,
                              ),
                            );
                        _note.clear();
                        showAppMessage(context, 'Behaviour note saved.');
                      },
                      child: const Text('Log note'),
                    ),
                  ),
                ],
              ),
            ),
          if (canLog) const SizedBox(height: 16),
          if (incidents.isEmpty)
            const EmptyState(
              title: 'No behaviour notes',
              message:
                  'Points and incidents for visible students will appear here.',
              icon: AppIcons.behavior,
            ),
          for (final incident in incidents)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: RecordTile(
                  title:
                      '${repo.studentById(incident.studentId).name} · ${incident.category}',
                  subtitle:
                      '${incident.note} · ${incident.reportedBy} · ${Formatters.date(incident.date)}',
                  trailing: StatusChip(
                    label:
                        '${incident.points > 0 ? '+' : ''}${incident.points}',
                    color:
                        incident.points >= 0
                            ? AppColors.success
                            : AppColors.danger,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LeavePage extends ConsumerStatefulWidget {
  const LeavePage({super.key});

  @override
  ConsumerState<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends ConsumerState<LeavePage> {
  final _reason = TextEditingController();
  DateTime _from = DateTime.now();
  DateTime _to = DateTime.now();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final leaves = CampusAccess.leaves(repo, user);
    final canDecide =
        user.role == UserRole.admin || user.role == UserRole.teacher;
    return PageScaffold(
      title: 'Leave',
      subtitle: 'Apply, review, and keep a decision trail.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _reason,
                  decoration: const InputDecoration(labelText: 'Reason'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(isFrom: true),
                        child: Text('From ${Formatters.date(_from)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(isFrom: false),
                        child: Text('To ${Formatters.date(_to)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: () {
                      if (_reason.text.trim().isEmpty) return;
                      ref
                          .read(campusTickProvider.notifier)
                          .mutate(
                            (r) => r.applyLeave(
                              requester: user.name,
                              role: user.role.label,
                              from: _from,
                              to: _to.isBefore(_from) ? _from : _to,
                              reason: _reason.text.trim(),
                            ),
                          );
                      _reason.clear();
                      showAppMessage(context, 'Leave request submitted.');
                    },
                    child: const Text('Submit request'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (leaves.isEmpty)
            const EmptyState(
              title: 'No leave requests',
              message: 'Submitted requests and decisions will appear here.',
              icon: AppIcons.leave,
            ),
          for (final leave in leaves)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${leave.requester} · ${leave.role}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${Formatters.date(leave.from)} – ${Formatters.date(leave.to)} · ${leave.reason}',
                    ),
                    const SizedBox(height: 6),
                    StatusChip(
                      label: leave.status.label,
                      color:
                          leave.status == LeaveStatus.approved
                              ? AppColors.success
                              : leave.status == LeaveStatus.rejected
                              ? AppColors.danger
                              : AppColors.warning,
                    ),
                    if (canDecide && leave.status == LeaveStatus.pending) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (r) => r.decideLeave(
                                      leave.id,
                                      LeaveStatus.approved,
                                      user.name,
                                    ),
                                  );
                              showAppMessage(
                                context,
                                'Leave approved for ${leave.requester}.',
                              );
                            },
                            child: const Text('Approve'),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              ref
                                  .read(campusTickProvider.notifier)
                                  .mutate(
                                    (r) => r.decideLeave(
                                      leave.id,
                                      LeaveStatus.rejected,
                                      user.name,
                                    ),
                                  );
                              showAppMessage(
                                context,
                                'Leave rejected for ${leave.requester}.',
                              );
                            },
                            child: const Text('Reject'),
                          ),
                        ],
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

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _from : _to,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 120)),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
        if (_to.isBefore(_from)) _to = _from;
      } else {
        _to = picked;
      }
    });
  }
}

class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _audience = 'Everyone';

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final notices = CampusAccess.notices(repo, user);
    final canPost =
        user.role == UserRole.admin || user.role == UserRole.teacher;
    return PageScaffold(
      title: 'Notices',
      subtitle: 'Pinned announcements for the whole community.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canPost)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _title,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _body,
                    decoration: const InputDecoration(labelText: 'Message'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _audience,
                    items: const [
                      DropdownMenuItem(
                        value: 'Everyone',
                        child: Text('Everyone'),
                      ),
                      DropdownMenuItem(
                        value: 'Parents',
                        child: Text('Parents'),
                      ),
                      DropdownMenuItem(
                        value: 'Students',
                        child: Text('Students'),
                      ),
                      DropdownMenuItem(value: 'Staff', child: Text('Staff')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _audience = value);
                    },
                    decoration: const InputDecoration(labelText: 'Audience'),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton(
                      onPressed: () {
                        if (_title.text.trim().isEmpty) return;
                        ref
                            .read(campusTickProvider.notifier)
                            .mutate(
                              (r) => r.addNotice(
                                _title.text.trim(),
                                _body.text.trim(),
                                _audience,
                                user.name,
                              ),
                            );
                        _title.clear();
                        _body.clear();
                        showAppMessage(context, 'Notice published.');
                      },
                      child: const Text('Publish notice'),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (notices.isEmpty)
            const EmptyState(
              title: 'No notices',
              message: 'Announcements for your role will appear here.',
              icon: AppIcons.notices,
            ),
          for (final notice in notices)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(notice.title),
                  subtitle: Text(
                    '${notice.body}\n${notice.audience} · ${Formatters.date(notice.postedOn)}',
                  ),
                  trailing:
                      notice.pinned
                          ? const StatusChip(
                            label: 'Pinned',
                            color: AppColors.copper,
                          )
                          : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MessagesPage extends ConsumerStatefulWidget {
  const MessagesPage({super.key});

  @override
  ConsumerState<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends ConsumerState<MessagesPage> {
  String? _to;
  final _body = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final recipients = CampusAccess.messageRecipients(repo, user);
    _to ??= CampusAccess.defaultRecipient(repo, user);
    final messages = CampusAccess.messages(repo, user);
    return PageScaffold(
      title: 'Messages',
      subtitle: 'Direct notes between staff, students, and families.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: _to,
                  items: [
                    for (final name in recipients)
                      DropdownMenuItem(value: name, child: Text(name)),
                  ],
                  onChanged: (value) => setState(() => _to = value),
                  decoration: const InputDecoration(labelText: 'To'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _body,
                  decoration: const InputDecoration(labelText: 'Message'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: () {
                      if (_body.text.trim().isEmpty || _to == null) return;
                      ref
                          .read(campusTickProvider.notifier)
                          .mutate(
                            (r) => r.sendMessage(
                              from: user.name,
                              to: _to!,
                              body: _body.text.trim(),
                            ),
                          );
                      _body.clear();
                      showAppMessage(context, 'Message sent to $_to.');
                    },
                    child: const Text('Send'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (messages.isEmpty)
            const EmptyState(
              title: 'No messages yet',
              message:
                  'Your conversations with staff and families will appear here.',
              icon: AppIcons.messages,
            ),
          for (final message in messages.reversed)
            Align(
              alignment:
                  message.from == user.name
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color:
                          message.from == user.name
                              ? AppColors.navy
                              : Theme.of(context).cardTheme.color ??
                                  Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${message.from} → ${message.to} · ${Formatters.time(message.sentAt)}',
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(
                              color:
                                  message.from == user.name
                                      ? Colors.white70
                                      : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message.body,
                            style: TextStyle(
                              color:
                                  message.from == user.name
                                      ? Colors.white
                                      : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final events = [...ref.read(campusRepositoryProvider).events()]
      ..sort((a, b) => a.date.compareTo(b.date));
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final leading = first.weekday - 1;
    return PageScaffold(
      title: 'Calendar',
      subtitle: 'Exams, meetings, events, and holidays.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCard(
            child: Column(
              children: [
                Text(
                  Formatters.month(now),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                      Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cell = (constraints.maxWidth - 36) / 7;
                    return Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (
                          var index = 0;
                          index < leading + daysInMonth;
                          index++
                        )
                          SizedBox(
                            width: cell,
                            height: 36,
                            child:
                                index < leading
                                    ? const SizedBox.shrink()
                                    : Builder(
                                      builder: (context) {
                                        final day = index - leading + 1;
                                        final date = DateTime(
                                          now.year,
                                          now.month,
                                          day,
                                        );
                                        final hasEvent = events.any(
                                          (event) =>
                                              event.date.year == date.year &&
                                              event.date.month == date.month &&
                                              event.date.day == date.day,
                                        );
                                        final isToday = day == now.day;
                                        return DecoratedBox(
                                          decoration: BoxDecoration(
                                            color:
                                                isToday
                                                    ? AppColors.navy.withValues(
                                                      alpha: 0.12,
                                                    )
                                                    : hasEvent
                                                    ? AppColors.copper
                                                        .withValues(alpha: 0.16)
                                                    : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '$day',
                                              style: TextStyle(
                                                fontWeight:
                                                    isToday || hasEvent
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Upcoming'),
          for (final event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: StatusChip(label: event.kind, color: AppColors.navy),
                  title: Text(event.title),
                  subtitle: Text(
                    '${Formatters.date(event.date)} · ${event.location}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MeetingsPage extends ConsumerWidget {
  const MeetingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final meetings = ref.read(campusRepositoryProvider).meetings();
    return PageScaffold(
      title: 'Parent-teacher meetings',
      subtitle: 'Book an open slot with a teacher.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final meeting in meetings)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: CardActionRow(
                  action:
                      user.role == UserRole.parent
                          ? FilledButton(
                            onPressed:
                                meeting.bookedBy != null
                                    ? null
                                    : () {
                                      ref
                                          .read(campusTickProvider.notifier)
                                          .mutate(
                                            (r) => r.bookMeeting(
                                              meeting.id,
                                              user.name,
                                              user.name,
                                            ),
                                          );
                                      showAppMessage(
                                        context,
                                        'Meeting booked with ${meeting.teacher}.',
                                      );
                                    },
                            child: Text(
                              meeting.bookedBy == user.name ? 'Booked' : 'Book',
                            ),
                          )
                          : StatusChip(
                            label: meeting.bookedBy == null ? 'Open' : 'Booked',
                            color:
                                meeting.bookedBy == null
                                    ? AppColors.sage
                                    : AppColors.navy,
                          ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meeting.teacher,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${Formatters.day(meeting.when)} · ${Formatters.time(meeting.when)} · ${meeting.mode}',
                      ),
                      Text(
                        meeting.bookedBy == null
                            ? 'Open'
                            : 'Booked by ${meeting.bookedBy}',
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

class ConsentsPage extends ConsumerWidget {
  const ConsentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(campusTickProvider);
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final selectedId = ref.watch(selectedChildProvider);
    final consents = repo.consents().where((c) {
      if (user.role == UserRole.parent) {
        final ids = CampusAccess.studentIds(repo, user, childId: selectedId);
        return ids.contains(c.studentId);
      }
      return true;
    });
    return PageScaffold(
      title: 'Consents',
      subtitle: 'Trip, photo, and activity permissions.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ChildSwitcher(),
          if (consents.isEmpty)
            const EmptyState(
              title: 'No consent forms',
              message: 'Trip and activity permissions will appear here.',
              icon: AppIcons.consents,
            ),
          for (final consent in consents)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: CardActionRow(
                  action:
                      user.role == UserRole.parent && !consent.answered
                          ? Wrap(
                            spacing: 8,
                            children: [
                              OutlinedButton(
                                onPressed: () {
                                  ref
                                      .read(campusTickProvider.notifier)
                                      .mutate(
                                        (r) => r.answerConsent(
                                          consent.id,
                                          false,
                                          user.name,
                                        ),
                                      );
                                  showAppMessage(context, 'Consent declined.');
                                },
                                child: const Text('Decline'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  ref
                                      .read(campusTickProvider.notifier)
                                      .mutate(
                                        (r) => r.answerConsent(
                                          consent.id,
                                          true,
                                          user.name,
                                        ),
                                      );
                                  showAppMessage(context, 'Consent granted.');
                                },
                                child: const Text('Grant'),
                              ),
                            ],
                          )
                          : StatusChip(
                            label:
                                consent.answered
                                    ? (consent.granted ? 'Granted' : 'Declined')
                                    : 'Awaiting',
                            color:
                                !consent.answered
                                    ? AppColors.warning
                                    : consent.granted
                                    ? AppColors.success
                                    : AppColors.danger,
                          ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consent.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(repo.studentById(consent.studentId).name),
                      Text(
                        consent.answered
                            ? (consent.granted ? 'Granted' : 'Declined')
                            : 'Awaiting response',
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
