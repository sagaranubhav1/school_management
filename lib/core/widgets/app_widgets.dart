import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/enums.dart';
import '../di/providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../utils/breakpoints.dart';
import '../utils/formatters.dart';
import 'app_shimmer.dart';

export 'app_shimmer.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card =
        onTap == null
            ? Card(child: Padding(padding: padding, child: child))
            : Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                mouseCursor: SystemMouseCursors.click,
                child: Padding(padding: padding, child: child),
              ),
            );
    return SizedBox(width: double.infinity, child: card);
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                  ),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class KpiTile extends StatelessWidget {
  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tone = AppColors.navy,
    this.hint,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color tone;
  final String? hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final resolvedTone =
        dark && tone == AppColors.navy ? const Color(0xFFB7C9DC) : tone;
    final card = AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: resolvedTone.withValues(alpha: dark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: resolvedTone),
              ),
              const Spacer(),
              if (onTap != null)
                Icon(
                  AppIcons.open,
                  size: 18,
                  color: resolvedTone.withValues(alpha: 0.8),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          if (hint != null)
            Text(
              hint!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
            ),
        ],
      ),
    );

    if (onTap == null) return card;

    return Semantics(
      button: true,
      label: hint == null ? '$label, $value' : '$label, $value. $hint',
      onTap: onTap,
      excludeSemantics: true,
      child: card,
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.background,
  });

  final String label;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 42,
    this.color,
  });

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? AppColors.navy;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: tone.withValues(alpha: 0.14),
      child: Text(
        Formatters.initials(name),
        style: TextStyle(color: tone, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = AppIcons.inbox,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class PageScaffold extends ConsumerStatefulWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions,
    this.skeleton,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget>? actions;
  final Widget? skeleton;

  @override
  ConsumerState<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends ConsumerState<PageScaffold> {
  final _gateKey = GlobalKey<PageSkeletonGateState>();

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    final path = GoRouterState.of(context).uri.path;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
        if (widget.subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.subtitle!,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
            ),
          ),
      ],
    );

    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.read(campusTickProvider.notifier).mutate((_) {});
          await _gateKey.currentState?.replay();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (compact && widget.actions != null) ...[
              heading,
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: widget.actions!),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: heading),
                  if (widget.actions != null) ...widget.actions!,
                ],
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: PageSkeletonGate(
                key: _gateKey,
                path: path,
                skeleton: widget.skeleton ?? PageSkeletons.forPath(path),
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardActionRow extends StatelessWidget {
  const CardActionRow({super.key, required this.child, this.action});

  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    if (action == null) return child;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [child, const SizedBox(height: 12), action!],
          );
        }
        return Row(
          children: [
            Expanded(child: child),
            const SizedBox(width: 12),
            action!,
          ],
        );
      },
    );
  }
}

class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 520 && trailing != null;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null)
              Text(
                subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
          ],
        );
        final body = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(child: text),
            if (!stacked && trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        );
        if (!stacked) return body;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [body, const SizedBox(height: 10), trailing!],
        );
      },
    );
  }
}

class ChildSwitcher extends ConsumerWidget {
  const ChildSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null || user.role != UserRole.parent) {
      return const SizedBox.shrink();
    }
    final students = ref.read(campusRepositoryProvider).studentsFor(user);
    if (students.isEmpty) return const SizedBox.shrink();
    final selected = ref.watch(selectedChildProvider) ?? students.first.id;
    if (ref.read(selectedChildProvider) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedChildProvider.notifier).select(students.first.id);
      });
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final student in students)
            ChoiceChip(
              label: Text(student.name),
              selected: selected == student.id,
              onSelected:
                  (_) => ref
                      .read(selectedChildProvider.notifier)
                      .select(student.id),
            ),
        ],
      ),
    );
  }
}

class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option),
            selected: selected == option,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }
}

class MetricStrip extends StatelessWidget {
  const MetricStrip({super.key, required this.items});

  final List<(String, String, Color)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final item in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: item.$3.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$2, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  item.$1,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(AppIcons.search),
      ),
    );
  }
}

void showAppMessage(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final dark = Theme.of(context).brightness == Brightness.dark;
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 2200),
      behavior: SnackBarBehavior.floating,
      elevation: 10,
      backgroundColor: dark ? const Color(0xFF1C2740) : AppColors.navy,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: Colors.white.withValues(alpha: dark ? 0.10 : 0.08),
        ),
      ),
      content: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              AppIcons.check,
              size: 18,
              color: Color(0xFF7DDBB0),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            visualDensity: VisualDensity.compact,
            onPressed: messenger.hideCurrentSnackBar,
            icon: Icon(
              AppIcons.close,
              size: 18,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    ),
  );
}
