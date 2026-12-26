import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/enums.dart';
import '../../domain/entities/models.dart';
import '../access/campus_access.dart';
import '../di/providers.dart';
import '../router/nav_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'app_widgets.dart';

Future<void> showCommandSearch(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _CommandSearchSheet(),
  );
}

class _CommandSearchSheet extends ConsumerStatefulWidget {
  const _CommandSearchSheet();

  @override
  ConsumerState<_CommandSearchSheet> createState() =>
      _CommandSearchSheetState();
}

class _CommandSearchSheetState extends ConsumerState<_CommandSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user!;
    final repo = ref.read(campusRepositoryProvider);
    final q = _query.trim().toLowerCase();
    final modules =
        navFor(user.role).where((item) {
          if (q.isEmpty) return true;
          return item.label.toLowerCase().contains(q) ||
              item.group.toLowerCase().contains(q);
        }).toList();
    final canOpenStudents = navFor(
      user.role,
    ).any((item) => item.path == '/students');
    final students =
        !canOpenStudents
            ? const <Student>[]
            : repo
                .studentsFor(user)
                .where((student) {
                  if (q.isEmpty) return false;
                  return student.name.toLowerCase().contains(q) ||
                      student.admissionNo.toLowerCase().contains(q) ||
                      student.program.toLowerCase().contains(q);
                })
                .take(8)
                .toList();
    final staff =
        user.role == UserRole.admin
            ? repo
                .staff()
                .where((member) {
                  if (q.isEmpty) return false;
                  return member.name.toLowerCase().contains(q) ||
                      member.department.toLowerCase().contains(q);
                })
                .take(6)
                .toList()
            : const <StaffMember>[];
    final notices =
        CampusAccess.notices(repo, user)
            .where((notice) {
              if (q.isEmpty) return false;
              return notice.title.toLowerCase().contains(q) ||
                  notice.body.toLowerCase().contains(q);
            })
            .take(5)
            .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search modules, students, staff, or notices',
                  prefixIcon: Icon(AppIcons.search),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                children: [
                  if (students.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                      child: Text(
                        'Students',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    for (final student in students)
                      ListTile(
                        leading: InitialsAvatar(name: student.name, size: 36),
                        title: Text(student.name),
                        subtitle: Text(
                          '${student.admissionNo} · ${student.classLabel}',
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/students/${student.id}');
                        },
                      ),
                  ],
                  if (staff.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                      child: Text(
                        'Staff',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    for (final member in staff)
                      ListTile(
                        leading: InitialsAvatar(
                          name: member.name,
                          size: 36,
                          color: AppColors.sage,
                        ),
                        title: Text(member.name),
                        subtitle: Text('${member.role} · ${member.department}'),
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/staff');
                        },
                      ),
                  ],
                  if (notices.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                      child: Text(
                        'Notices',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                    for (final notice in notices)
                      ListTile(
                        leading: const Icon(AppIcons.notices),
                        title: Text(notice.title),
                        subtitle: Text(
                          notice.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          context.go('/notices');
                        },
                      ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                    child: Text(
                      'Modules',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                  if (modules.isEmpty &&
                      students.isEmpty &&
                      staff.isEmpty &&
                      notices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyState(
                        title: 'No matches',
                        message:
                            'Try a module name, student, or admission number.',
                      ),
                    )
                  else
                    for (final item in modules)
                      ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        subtitle: Text(item.group),
                        trailing: const Icon(AppIcons.chevron, size: 18),
                        onTap: () {
                          Navigator.pop(context);
                          context.go(item.path);
                        },
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchLaunchButton extends ConsumerWidget {
  const SearchLaunchButton({super.key, this.expanded = false});

  final bool expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!expanded) {
      return IconButton(
        tooltip: 'Search',
        onPressed: () => showCommandSearch(context, ref),
        icon: const Icon(AppIcons.search),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showCommandSearch(context, ref),
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color:
              Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkCard
                  : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            const Icon(AppIcons.search, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Search campus',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
            Text('⌘K', style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
