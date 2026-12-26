import 'package:flutter/material.dart';

import 'app_shimmer.dart';

class PageSkeletons {
  const PageSkeletons._();

  static Widget forPath(String path) {
    if (path.startsWith('/students/')) return const StudentDetailPageSkeleton();
    return switch (path) {
      '/' => const DashboardPageSkeleton(),
      '/profile' => const StudentDetailPageSkeleton(),
      '/students' => const StudentsPageSkeleton(),
      '/staff' => const StaffPageSkeleton(),
      '/admissions' => const AdmissionsPageSkeleton(),
      '/attendance' => const AttendancePageSkeleton(),
      '/timetable' => const TimetablePageSkeleton(),
      '/courses' => const CoursesPageSkeleton(),
      '/assignments' => const AssignmentsPageSkeleton(),
      '/gradebook' => const GradebookPageSkeleton(),
      '/exams' => const ExamsPageSkeleton(),
      '/fees' => const FeesPageSkeleton(),
      '/library' => const LibraryPageSkeleton(),
      '/transport' => const TransportPageSkeleton(),
      '/hostel' => const HostelPageSkeleton(),
      '/health' => const HealthPageSkeleton(),
      '/behavior' => const BehaviorPageSkeleton(),
      '/leave' => const LeavePageSkeleton(),
      '/notices' => const NoticesPageSkeleton(),
      '/messages' => const MessagesPageSkeleton(),
      '/calendar' => const CalendarPageSkeleton(),
      '/meetings' => const MeetingsPageSkeleton(),
      '/consents' => const ConsentsPageSkeleton(),
      '/canteen' => const CanteenPageSkeleton(),
      '/inventory' => const InventoryPageSkeleton(),
      '/visitors' => const VisitorsPageSkeleton(),
      '/hr' => const HrPageSkeleton(),
      '/placements' => const PlacementsPageSkeleton(),
      '/alumni' => const AlumniPageSkeleton(),
      '/warnings' => const WarningsPageSkeleton(),
      '/reports' => const ReportsPageSkeleton(),
      '/settings' => const SettingsPageSkeleton(),
      _ => const FallbackPageSkeleton(),
    };
  }
}

class SkeletonSearchBar extends StatelessWidget {
  const SkeletonSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonBox(width: double.infinity, height: 52, radius: 14);
  }
}

class SkeletonSectionLabel extends StatelessWidget {
  const SkeletonSectionLabel({super.key, this.width = 128});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SkeletonLine(width: width, height: 16);
  }
}

class SkeletonActionCard extends StatelessWidget {
  const SkeletonActionCard({
    super.key,
    this.lines = 2,
    this.actionWidth = 108,
    this.showChip = false,
  });

  final int lines;
  final double actionWidth;
  final bool showChip;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SkeletonLine(width: 180, height: 16)),
              const SizedBox(width: 12),
              if (showChip)
                const SkeletonChip(width: 72)
              else
                SkeletonBox(width: actionWidth, height: 40, radius: 14),
            ],
          ),
          const SizedBox(height: 10),
          const SkeletonLine(width: 240, height: 12),
          if (lines > 1) ...[
            const SizedBox(height: 8),
            const SkeletonLine(width: 200, height: 12),
          ],
          if (lines > 2) ...[
            const SizedBox(height: 8),
            const SkeletonLine(width: 160, height: 12),
          ],
        ],
      ),
    );
  }
}

class DashboardPageSkeleton extends StatelessWidget {
  const DashboardPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              SkeletonBox(width: 42, height: 42, radius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 120, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 220, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonLine(width: 96, height: 12),
        SizedBox(height: 10),
        SkeletonFilterRow(count: 4),
        SizedBox(height: 16),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonSectionLabel(width: 140),
              SizedBox(height: 8),
              _AttentionRowSkeleton(),
              _AttentionRowSkeleton(),
              _AttentionRowSkeleton(),
              _AttentionRowSkeleton(),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonKpiGrid(),
        SizedBox(height: 20),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonSectionLabel(width: 150),
              SizedBox(height: 16),
              SkeletonBox(width: double.infinity, height: 160, radius: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _AttentionRowSkeleton extends StatelessWidget {
  const _AttentionRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SkeletonBox(width: 22, height: 22, radius: 8),
          SizedBox(width: 12),
          Expanded(child: SkeletonLine(width: 220, height: 13)),
          SkeletonBox(width: 16, height: 16, radius: 6),
        ],
      ),
    );
  }
}

class StudentsPageSkeleton extends StatelessWidget {
  const StudentsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonSearchBar(),
        SizedBox(height: 12),
        SkeletonFilterRow(count: 5),
        SizedBox(height: 16),
        SkeletonMetricStrip(),
        SizedBox(height: 16),
        SkeletonListTile(),
        SizedBox(height: 10),
        SkeletonListTile(),
        SizedBox(height: 10),
        SkeletonListTile(),
        SizedBox(height: 10),
        SkeletonListTile(),
      ],
    );
  }
}

class StudentDetailPageSkeleton extends StatelessWidget {
  const StudentDetailPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonFilterRow(count: 5),
        SizedBox(height: 16),
        SkeletonCard(
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
              _InfoBone(),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonCard(
          child: Row(
            children: [
              SkeletonBox(width: 22, height: 22, radius: 8),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 120, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 200, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoBone extends StatelessWidget {
  const _InfoBone();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLine(width: 72, height: 10),
          SizedBox(height: 8),
          SkeletonLine(width: 120, height: 14),
        ],
      ),
    );
  }
}

class StaffPageSkeleton extends StatelessWidget {
  const StaffPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonSearchBar(),
        SizedBox(height: 16),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 10),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 10),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 10),
        SkeletonListTile(showTrailing: false),
      ],
    );
  }
}

class AdmissionsPageSkeleton extends StatelessWidget {
  const AdmissionsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 4),
        SizedBox(height: 16),
        SkeletonFilterRow(count: 6),
        SizedBox(height: 16),
        _AdmissionCardSkeleton(),
        SizedBox(height: 10),
        _AdmissionCardSkeleton(),
      ],
    );
  }
}

class _AdmissionCardSkeleton extends StatelessWidget {
  const _AdmissionCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SkeletonLine(width: 160, height: 16)),
              SkeletonChip(width: 78),
            ],
          ),
          SizedBox(height: 10),
          SkeletonLine(width: 240, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 180, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 210, height: 12),
          SizedBox(height: 12),
          SkeletonFilterRow(count: 5),
        ],
      ),
    );
  }
}

class AttendancePageSkeleton extends StatelessWidget {
  const AttendancePageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonFilterRow(count: 4),
        SizedBox(height: 16),
        SkeletonMetricStrip(count: 4),
        SizedBox(height: 16),
        _AttendanceRowSkeleton(),
        SizedBox(height: 8),
        _AttendanceRowSkeleton(),
        SizedBox(height: 8),
        _AttendanceRowSkeleton(),
        SizedBox(height: 8),
        _AttendanceRowSkeleton(),
      ],
    );
  }
}

class _AttendanceRowSkeleton extends StatelessWidget {
  const _AttendanceRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SkeletonCircle(),
          SkeletonLine(width: 140, height: 14),
          SkeletonChip(width: 46),
          SkeletonChip(width: 58),
          SkeletonChip(width: 42),
          SkeletonChip(width: 64),
        ],
      ),
    );
  }
}

class TimetablePageSkeleton extends StatelessWidget {
  const TimetablePageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonFilterRow(count: 4),
        SizedBox(height: 16),
        _TimetableDaySkeleton(showToday: true),
        SizedBox(height: 12),
        _TimetableDaySkeleton(),
        SizedBox(height: 12),
        _TimetableDaySkeleton(),
      ],
    );
  }
}

class _TimetableDaySkeleton extends StatelessWidget {
  const _TimetableDaySkeleton({this.showToday = false});

  final bool showToday;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SkeletonLine(width: 48, height: 16),
              if (showToday) ...[
                const SizedBox(width: 8),
                const SkeletonChip(width: 62),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const _PeriodRowSkeleton(),
          const SizedBox(height: 10),
          const _PeriodRowSkeleton(),
          const SizedBox(height: 10),
          const _PeriodRowSkeleton(),
        ],
      ),
    );
  }
}

class _PeriodRowSkeleton extends StatelessWidget {
  const _PeriodRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonChip(width: 52),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(width: 120, height: 13),
              SizedBox(height: 6),
              SkeletonLine(width: 180, height: 11),
            ],
          ),
        ),
      ],
    );
  }
}

class CoursesPageSkeleton extends StatelessWidget {
  const CoursesPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 2),
        SizedBox(height: 16),
        SkeletonActionCard(lines: 3, actionWidth: 96),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, actionWidth: 96),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, actionWidth: 96),
      ],
    );
  }
}

class AssignmentsPageSkeleton extends StatelessWidget {
  const AssignmentsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonFilterRow(count: 4),
        SizedBox(height: 16),
        SkeletonActionCard(lines: 3, showChip: true),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, showChip: true),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, showChip: true),
      ],
    );
  }
}

class GradebookPageSkeleton extends StatelessWidget {
  const GradebookPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonSearchBar(),
        SizedBox(height: 16),
        _GradebookCardSkeleton(),
        SizedBox(height: 12),
        _GradebookCardSkeleton(),
      ],
    );
  }
}

class _GradebookCardSkeleton extends StatelessWidget {
  const _GradebookCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        children: [
          Row(
            children: [
              SkeletonCircle(),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 140, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 100, height: 11),
                  ],
                ),
              ),
              SkeletonChip(width: 58),
            ],
          ),
          SizedBox(height: 14),
          _GradeRowSkeleton(),
          SizedBox(height: 10),
          _GradeRowSkeleton(),
          SizedBox(height: 10),
          _GradeRowSkeleton(),
        ],
      ),
    );
  }
}

class _GradeRowSkeleton extends StatelessWidget {
  const _GradeRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: SkeletonLine(width: 180, height: 12)),
        SkeletonBox(width: 72, height: 36, radius: 12),
      ],
    );
  }
}

class ExamsPageSkeleton extends StatelessWidget {
  const ExamsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ExamRowSkeleton(),
        SizedBox(height: 10),
        _ExamRowSkeleton(),
        SizedBox(height: 10),
        _ExamRowSkeleton(),
        SizedBox(height: 10),
        _ExamRowSkeleton(),
      ],
    );
  }
}

class _ExamRowSkeleton extends StatelessWidget {
  const _ExamRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Row(
        children: [
          SkeletonBox(width: 22, height: 22, radius: 8),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(width: 180, height: 14),
                SizedBox(height: 8),
                SkeletonLine(width: 230, height: 11),
              ],
            ),
          ),
          SkeletonChip(width: 78),
        ],
      ),
    );
  }
}

class FeesPageSkeleton extends StatelessWidget {
  const FeesPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(),
        SizedBox(height: 16),
        SkeletonFilterRow(count: 5),
        SizedBox(height: 16),
        _InvoiceCardSkeleton(),
        SizedBox(height: 10),
        _InvoiceCardSkeleton(paid: true),
        SizedBox(height: 10),
        _InvoiceCardSkeleton(),
      ],
    );
  }
}

class _InvoiceCardSkeleton extends StatelessWidget {
  const _InvoiceCardSkeleton({this.paid = false});

  final bool paid;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: SkeletonLine(width: 200, height: 16)),
              SkeletonChip(width: 72),
            ],
          ),
          const SizedBox(height: 10),
          const SkeletonLine(width: 180, height: 12),
          const SizedBox(height: 8),
          const SkeletonLine(width: 240, height: 12),
          const SizedBox(height: 12),
          SkeletonBox(width: paid ? 118 : 148, height: 40, radius: 14),
        ],
      ),
    );
  }
}

class LibraryPageSkeleton extends StatelessWidget {
  const LibraryPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(),
        SizedBox(height: 16),
        SkeletonSearchBar(),
        SizedBox(height: 16),
        SkeletonSectionLabel(width: 96),
        SizedBox(height: 12),
        SkeletonActionCard(actionWidth: 78),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 78),
        SizedBox(height: 16),
        SkeletonSectionLabel(width: 110),
        SizedBox(height: 12),
        SkeletonListTile(showAvatar: false),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false),
      ],
    );
  }
}

class TransportPageSkeleton extends StatelessWidget {
  const TransportPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RouteCardSkeleton(),
        SizedBox(height: 10),
        _RouteCardSkeleton(),
        SizedBox(height: 10),
        _RouteCardSkeleton(),
      ],
    );
  }
}

class _RouteCardSkeleton extends StatelessWidget {
  const _RouteCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: SkeletonLine(width: 140, height: 16)),
              SkeletonChip(width: 78),
            ],
          ),
          SizedBox(height: 10),
          SkeletonLine(width: 220, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 120, height: 12),
          SizedBox(height: 12),
          SkeletonBox(width: double.infinity, height: 8, radius: 8),
          SizedBox(height: 12),
          SkeletonFilterRow(count: 3),
        ],
      ),
    );
  }
}

class HostelPageSkeleton extends StatelessWidget {
  const HostelPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(),
        SizedBox(height: 16),
        SkeletonActionCard(lines: 3, actionWidth: 96),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, actionWidth: 96),
        SizedBox(height: 10),
        SkeletonActionCard(lines: 3, actionWidth: 96),
      ],
    );
  }
}

class HealthPageSkeleton extends StatelessWidget {
  const HealthPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HealthCardSkeleton(),
        SizedBox(height: 10),
        _HealthCardSkeleton(),
        SizedBox(height: 10),
        _HealthCardSkeleton(),
      ],
    );
  }
}

class _HealthCardSkeleton extends StatelessWidget {
  const _HealthCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLine(width: 160, height: 16),
          SizedBox(height: 10),
          SkeletonLine(width: 240, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 210, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 140, height: 12),
          SizedBox(height: 8),
          SkeletonLine(width: 200, height: 12),
        ],
      ),
    );
  }
}

class BehaviorPageSkeleton extends StatelessWidget {
  const BehaviorPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            children: [
              SkeletonBox(width: double.infinity, height: 56, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 56, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SkeletonBox(width: 108, height: 42, radius: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonListTile(showAvatar: false),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false),
      ],
    );
  }
}

class LeavePageSkeleton extends StatelessWidget {
  const LeavePageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            children: [
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: SkeletonBox(height: 42, radius: 14)),
                  SizedBox(width: 8),
                  Expanded(child: SkeletonBox(height: 42, radius: 14)),
                ],
              ),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SkeletonBox(width: 140, height: 42, radius: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        _LeaveCardSkeleton(),
        SizedBox(height: 8),
        _LeaveCardSkeleton(),
      ],
    );
  }
}

class _LeaveCardSkeleton extends StatelessWidget {
  const _LeaveCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLine(width: 180, height: 16),
          SizedBox(height: 8),
          SkeletonLine(width: 240, height: 12),
          SizedBox(height: 10),
          SkeletonChip(width: 78),
          SizedBox(height: 12),
          Row(
            children: [
              SkeletonBox(width: 96, height: 40, radius: 14),
              SizedBox(width: 8),
              SkeletonBox(width: 88, height: 40, radius: 14),
            ],
          ),
        ],
      ),
    );
  }
}

class NoticesPageSkeleton extends StatelessWidget {
  const NoticesPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            children: [
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 88, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 56, radius: 14),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SkeletonBox(width: 138, height: 42, radius: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonListTile(showAvatar: false, lines: 3),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false, lines: 3),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false, lines: 3),
      ],
    );
  }
}

class MessagesPageSkeleton extends StatelessWidget {
  const MessagesPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            children: [
              SkeletonBox(width: double.infinity, height: 56, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 88, radius: 14),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SkeletonBox(width: 88, height: 42, radius: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: SkeletonBox(width: 240, height: 72, radius: 18),
        ),
        SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: SkeletonBox(width: 260, height: 64, radius: 18),
        ),
        SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: SkeletonBox(width: 210, height: 64, radius: 18),
        ),
      ],
    );
  }
}

class CalendarPageSkeleton extends StatelessWidget {
  const CalendarPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            children: [
              const SkeletonLine(width: 120, height: 16),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cell = (constraints.maxWidth - 36) / 7;
                  return Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < 35; i++)
                        SkeletonBox(width: cell, height: cell, radius: 10),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SkeletonSectionLabel(width: 100),
        const SizedBox(height: 12),
        const SkeletonListTile(showAvatar: false, showTrailing: false),
        const SizedBox(height: 10),
        const SkeletonListTile(showAvatar: false, showTrailing: false),
      ],
    );
  }
}

class MeetingsPageSkeleton extends StatelessWidget {
  const MeetingsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonActionCard(lines: 3, actionWidth: 78),
        SizedBox(height: 8),
        SkeletonActionCard(lines: 3, actionWidth: 78),
        SizedBox(height: 8),
        SkeletonActionCard(lines: 3, actionWidth: 78),
      ],
    );
  }
}

class ConsentsPageSkeleton extends StatelessWidget {
  const ConsentsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ConsentCardSkeleton(),
        SizedBox(height: 8),
        _ConsentCardSkeleton(),
        SizedBox(height: 8),
        _ConsentCardSkeleton(),
      ],
    );
  }
}

class _ConsentCardSkeleton extends StatelessWidget {
  const _ConsentCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLine(width: 180, height: 16),
          SizedBox(height: 8),
          SkeletonLine(width: 220, height: 12),
          SizedBox(height: 12),
          Row(
            children: [
              SkeletonBox(width: 88, height: 40, radius: 14),
              SizedBox(width: 8),
              SkeletonBox(width: 80, height: 40, radius: 14),
            ],
          ),
        ],
      ),
    );
  }
}

class CanteenPageSkeleton extends StatelessWidget {
  const CanteenPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MealCardSkeleton(today: true),
        SizedBox(height: 8),
        _MealCardSkeleton(),
        SizedBox(height: 8),
        _MealCardSkeleton(),
        SizedBox(height: 8),
        _MealCardSkeleton(),
      ],
    );
  }
}

class _MealCardSkeleton extends StatelessWidget {
  const _MealCardSkeleton({this.today = false});

  final bool today;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(width: 100, height: 16),
                SizedBox(height: 10),
                SkeletonLine(width: 220, height: 11),
                SizedBox(height: 8),
                SkeletonLine(width: 200, height: 11),
                SizedBox(height: 8),
                SkeletonLine(width: 180, height: 11),
              ],
            ),
          ),
          if (today) const SkeletonChip(width: 64),
        ],
      ),
    );
  }
}

class InventoryPageSkeleton extends StatelessWidget {
  const InventoryPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 2),
        SizedBox(height: 16),
        SkeletonActionCard(actionWidth: 112),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 112),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 112),
      ],
    );
  }
}

class VisitorsPageSkeleton extends StatelessWidget {
  const VisitorsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 2),
        SizedBox(height: 16),
        SkeletonCard(
          child: Column(
            children: [
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 10),
              SkeletonBox(width: double.infinity, height: 52, radius: 14),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: SkeletonBox(width: 108, height: 42, radius: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonListTile(showAvatar: false),
        SizedBox(height: 8),
        SkeletonListTile(showAvatar: false),
      ],
    );
  }
}

class HrPageSkeleton extends StatelessWidget {
  const HrPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 2),
        SizedBox(height: 16),
        SkeletonActionCard(actionWidth: 96),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 96, showChip: true),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 96),
      ],
    );
  }
}

class PlacementsPageSkeleton extends StatelessWidget {
  const PlacementsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonActionCard(actionWidth: 84),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 84),
        SizedBox(height: 8),
        SkeletonActionCard(actionWidth: 84),
      ],
    );
  }
}

class AlumniPageSkeleton extends StatelessWidget {
  const AlumniPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonSearchBar(),
        SizedBox(height: 16),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 8),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 8),
        SkeletonListTile(showTrailing: false),
        SizedBox(height: 8),
        SkeletonListTile(showTrailing: false),
      ],
    );
  }
}

class WarningsPageSkeleton extends StatelessWidget {
  const WarningsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(),
        SizedBox(height: 16),
        SkeletonFilterRow(count: 4),
        SizedBox(height: 16),
        SkeletonListTile(),
        SizedBox(height: 8),
        SkeletonListTile(),
        SizedBox(height: 8),
        SkeletonListTile(),
      ],
    );
  }
}

class ReportsPageSkeleton extends StatelessWidget {
  const ReportsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonMetricStrip(count: 4),
        SizedBox(height: 16),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonSectionLabel(width: 130),
              SizedBox(height: 6),
              SkeletonLine(width: 220, height: 11),
              SizedBox(height: 20),
              SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Center(
                        child: SkeletonBox(width: 28, height: 140, radius: 8),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SkeletonBox(width: 28, height: 88, radius: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonSectionLabel(width: 150),
              SizedBox(height: 12),
              SkeletonLine(width: 180, height: 12),
              SizedBox(height: 8),
              SkeletonLine(width: 160, height: 12),
              SizedBox(height: 8),
              SkeletonLine(width: 170, height: 12),
              SizedBox(height: 8),
              SkeletonLine(width: 150, height: 12),
            ],
          ),
        ),
        SizedBox(height: 16),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonSectionLabel(width: 100),
              SizedBox(height: 12),
              SkeletonLine(width: 180, height: 13),
              SizedBox(height: 8),
              SkeletonLine(width: 140, height: 11),
              SizedBox(height: 14),
              SkeletonLine(width: 200, height: 13),
              SizedBox(height: 8),
              SkeletonLine(width: 150, height: 11),
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsPageSkeleton extends StatelessWidget {
  const SettingsPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard(
      child: Column(
        children: [
          Row(
            children: [
              SkeletonCircle(),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 140, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 220, height: 11),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: SkeletonLine(width: 90, height: 14)),
              SkeletonBox(width: 48, height: 28, radius: 16),
            ],
          ),
          SizedBox(height: 18),
          Row(
            children: [
              SkeletonBox(width: 22, height: 22, radius: 8),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 80, height: 13),
                    SizedBox(height: 8),
                    SkeletonLine(width: 210, height: 11),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLine(width: 90, height: 13),
                SizedBox(height: 8),
                SkeletonLine(width: 260, height: 11),
              ],
            ),
          ),
          SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: SkeletonBox(width: 96, height: 40, radius: 14),
          ),
        ],
      ),
    );
  }
}

class FallbackPageSkeleton extends StatelessWidget {
  const FallbackPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(width: 160, height: 16),
              SizedBox(height: 12),
              SkeletonLine(width: double.infinity, height: 12),
              SizedBox(height: 8),
              SkeletonLine(width: 220, height: 12),
            ],
          ),
        ),
        SizedBox(height: 12),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(width: 140, height: 16),
              SizedBox(height: 12),
              SkeletonLine(width: double.infinity, height: 12),
              SizedBox(height: 8),
              SkeletonLine(width: 180, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

class LoginFormSkeleton extends StatelessWidget {
  const LoginFormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLine(width: 180, height: 28),
          SizedBox(height: 12),
          SkeletonLine(width: 240, height: 14),
          SizedBox(height: 28),
          SkeletonBox(width: double.infinity, height: 56, radius: 14),
          SizedBox(height: 14),
          SkeletonBox(width: double.infinity, height: 56, radius: 14),
          SizedBox(height: 20),
          SkeletonBox(width: double.infinity, height: 48, radius: 14),
          SizedBox(height: 24),
          SkeletonFilterRow(count: 6),
        ],
      ),
    );
  }
}

class SplashSkeleton extends StatelessWidget {
  const SplashSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(brightness: Brightness.dark),
      child: const AppShimmer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkeletonBox(width: 180, height: 10, radius: 8),
            SizedBox(height: 10),
            SkeletonBox(width: 132, height: 10, radius: 8),
          ],
        ),
      ),
    );
  }
}
