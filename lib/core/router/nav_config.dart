import 'package:flutter/material.dart';

import '../../domain/entities/enums.dart';
import '../theme/app_icons.dart';

class NavItem {
  const NavItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.group,
    required this.roles,
  });

  final String path;
  final String label;
  final IconData icon;
  final String group;
  final Set<UserRole> roles;
}

const allRoles = {
  UserRole.admin,
  UserRole.teacher,
  UserRole.student,
  UserRole.parent,
  UserRole.accountant,
  UserRole.librarian,
};

const navItems = <NavItem>[
  NavItem(
    path: '/',
    label: 'Home',
    icon: AppIcons.home,
    group: 'Overview',
    roles: allRoles,
  ),
  NavItem(
    path: '/profile',
    label: 'My profile',
    icon: AppIcons.students,
    group: 'Overview',
    roles: {UserRole.student, UserRole.parent},
  ),
  NavItem(
    path: '/students',
    label: 'Students',
    icon: AppIcons.students,
    group: 'People',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.accountant,
      UserRole.librarian,
    },
  ),
  NavItem(
    path: '/staff',
    label: 'Staff',
    icon: AppIcons.staff,
    group: 'People',
    roles: {UserRole.admin},
  ),
  NavItem(
    path: '/admissions',
    label: 'Admissions',
    icon: AppIcons.admissions,
    group: 'People',
    roles: {UserRole.admin},
  ),
  NavItem(
    path: '/attendance',
    label: 'Attendance',
    icon: AppIcons.attendance,
    group: 'Academics',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/timetable',
    label: 'Timetable',
    icon: AppIcons.timetable,
    group: 'Academics',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/courses',
    label: 'Courses',
    icon: AppIcons.courses,
    group: 'Academics',
    roles: {UserRole.admin, UserRole.teacher, UserRole.student},
  ),
  NavItem(
    path: '/assignments',
    label: 'Assignments',
    icon: AppIcons.assignments,
    group: 'Academics',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/gradebook',
    label: 'Gradebook',
    icon: AppIcons.gradebook,
    group: 'Academics',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/exams',
    label: 'Exams',
    icon: AppIcons.exams,
    group: 'Academics',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.student,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/fees',
    label: 'Fees',
    icon: AppIcons.fees,
    group: 'Finance',
    roles: {
      UserRole.admin,
      UserRole.accountant,
      UserRole.parent,
      UserRole.student,
    },
  ),
  NavItem(
    path: '/library',
    label: 'Library',
    icon: AppIcons.library,
    group: 'Campus',
    roles: {
      UserRole.admin,
      UserRole.librarian,
      UserRole.student,
      UserRole.teacher,
      UserRole.parent,
    },
  ),
  NavItem(
    path: '/transport',
    label: 'Transport',
    icon: AppIcons.transport,
    group: 'Campus',
    roles: {UserRole.admin, UserRole.parent, UserRole.student},
  ),
  NavItem(
    path: '/hostel',
    label: 'Hostel',
    icon: AppIcons.hostel,
    group: 'Campus',
    roles: {UserRole.admin, UserRole.student},
  ),
  NavItem(
    path: '/health',
    label: 'Health',
    icon: AppIcons.health,
    group: 'Campus',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.parent,
      UserRole.student,
    },
  ),
  NavItem(
    path: '/behavior',
    label: 'Behaviour',
    icon: AppIcons.behavior,
    group: 'Student life',
    roles: {
      UserRole.admin,
      UserRole.teacher,
      UserRole.parent,
      UserRole.student,
    },
  ),
  NavItem(
    path: '/leave',
    label: 'Leave',
    icon: AppIcons.leave,
    group: 'Student life',
    roles: allRoles,
  ),
  NavItem(
    path: '/notices',
    label: 'Notices',
    icon: AppIcons.notices,
    group: 'Connect',
    roles: allRoles,
  ),
  NavItem(
    path: '/messages',
    label: 'Messages',
    icon: AppIcons.messages,
    group: 'Connect',
    roles: allRoles,
  ),
  NavItem(
    path: '/calendar',
    label: 'Calendar',
    icon: AppIcons.calendar,
    group: 'Connect',
    roles: allRoles,
  ),
  NavItem(
    path: '/meetings',
    label: 'Meetings',
    icon: AppIcons.meetings,
    group: 'Connect',
    roles: {UserRole.admin, UserRole.teacher, UserRole.parent},
  ),
  NavItem(
    path: '/consents',
    label: 'Consents',
    icon: AppIcons.consents,
    group: 'Connect',
    roles: {UserRole.admin, UserRole.parent},
  ),
  NavItem(
    path: '/canteen',
    label: 'Canteen',
    icon: AppIcons.canteen,
    group: 'Campus',
    roles: {UserRole.admin, UserRole.student, UserRole.parent},
  ),
  NavItem(
    path: '/inventory',
    label: 'Inventory',
    icon: AppIcons.inventory,
    group: 'Operations',
    roles: {UserRole.admin, UserRole.accountant},
  ),
  NavItem(
    path: '/visitors',
    label: 'Gate',
    icon: AppIcons.visitors,
    group: 'Operations',
    roles: {UserRole.admin},
  ),
  NavItem(
    path: '/hr',
    label: 'HR & payroll',
    icon: AppIcons.hr,
    group: 'Operations',
    roles: {UserRole.admin, UserRole.accountant},
  ),
  NavItem(
    path: '/placements',
    label: 'Placements',
    icon: AppIcons.placements,
    group: 'Outcomes',
    roles: {UserRole.admin, UserRole.student, UserRole.teacher},
  ),
  NavItem(
    path: '/alumni',
    label: 'Alumni',
    icon: AppIcons.alumni,
    group: 'Outcomes',
    roles: {UserRole.admin},
  ),
  NavItem(
    path: '/warnings',
    label: 'Early warning',
    icon: AppIcons.warnings,
    group: 'Insights',
    roles: {UserRole.admin, UserRole.teacher},
  ),
  NavItem(
    path: '/reports',
    label: 'Reports',
    icon: AppIcons.reports,
    group: 'Insights',
    roles: {UserRole.admin, UserRole.accountant},
  ),
  NavItem(
    path: '/settings',
    label: 'Settings',
    icon: AppIcons.settings,
    group: 'Insights',
    roles: allRoles,
  ),
];

List<NavItem> navFor(UserRole role) =>
    navItems.where((item) => item.roles.contains(role)).toList();

List<NavItem> mobilePrimary(UserRole role) {
  final items = navFor(role);
  final preferred = switch (role) {
    UserRole.teacher => ['/', '/attendance', '/assignments', '/messages'],
    UserRole.parent => ['/', '/attendance', '/fees', '/messages'],
    UserRole.student => ['/', '/timetable', '/assignments', '/messages'],
    UserRole.accountant => ['/', '/fees', '/reports', '/messages'],
    UserRole.librarian => ['/', '/library', '/students', '/messages'],
    UserRole.admin => ['/', '/students', '/attendance', '/fees'],
  };
  return [
    for (final path in preferred) items.firstWhere((item) => item.path == path),
  ];
}
