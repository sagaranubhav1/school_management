import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/access/campus_access.dart';
import '../../../core/di/providers.dart';
import '../../../core/router/nav_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/breakpoints.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/command_search.dart';
import '../../../data/campus_store.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/models.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _drawerController = AdvancedDrawerController();
  GoRouter? _router;
  String? _lastLocation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (!identical(_router, router)) {
      _router?.routerDelegate.removeListener(_clearToastsOnRouteChange);
      _router = router;
      _router!.routerDelegate.addListener(_clearToastsOnRouteChange);
    }
  }

  void _clearToastsOnRouteChange() {
    if (!mounted) return;
    final location = GoRouterState.of(context).uri.path;
    if (_lastLocation == location) return;
    _lastLocation = location;
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_clearToastsOnRouteChange);
    _drawerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) return const SizedBox.shrink();
    ref.watch(campusTickProvider);
    final compact = Breakpoints.isCompact(context);
    final location = GoRouterState.of(context).uri.path;
    _lastLocation ??= location;
    final items = navFor(user.role);
    final unread =
        CampusAccess.notifications(
          ref.read(campusRepositoryProvider),
          user,
        ).where((n) => n.unread).length;
    final dark = Theme.of(context).brightness == Brightness.dark;

    if (compact) {
      final primary = mobilePrimary(user.role);
      final index = primary.indexWhere((item) => item.path == location);
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
              () => showCommandSearch(context, ref),
          const SingleActivator(LogicalKeyboardKey.keyK, control: true):
              () => showCommandSearch(context, ref),
        },
        child: Focus(
          autofocus: true,
          child: AdvancedDrawer(
            controller: _drawerController,
            backdropColor: dark ? AppColors.darkBg : AppColors.ink,
            openRatio: 0.72,
            openScale: 0.90,
            animationDuration: const Duration(milliseconds: 280),
            animationCurve: Curves.easeOutCubic,
            drawerSlideRatio: 0.18,
            childDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 24,
                  offset: const Offset(-6, 8),
                ),
              ],
            ),
            drawer: Material(
              color: dark ? AppColors.darkCard : Colors.white,
              child: _NavPanel(
                user: user,
                items: items,
                location: location,
                closeOnNavigate: true,
                floating: true,
                onCloseDrawer: _drawerController.hideDrawer,
              ),
            ),
            child: Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  tooltip: 'Menu',
                  onPressed: _drawerController.toggleDrawer,
                  icon: ValueListenableBuilder<AdvancedDrawerValue>(
                    valueListenable: _drawerController,
                    builder: (_, value, __) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Icon(
                          value.visible ? AppIcons.close : AppIcons.menu,
                          key: ValueKey<bool>(value.visible),
                        ),
                      );
                    },
                  ),
                ),
                title: Text(_titleFor(location, items)),
                actions: [
                  const SearchLaunchButton(),
                  IconButton(
                    tooltip: 'Notifications',
                    onPressed: () => _openNotifications(context, ref),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(AppIcons.notifications),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go('/login');
                    },
                    icon: const Icon(AppIcons.logout),
                  ),
                ],
              ),
              body: widget.child,
              bottomNavigationBar: NavigationBar(
                selectedIndex: index < 0 ? 0 : index,
                onDestinationSelected:
                    (value) => context.go(primary[value].path),
                destinations: [
                  for (final item in primary)
                    NavigationDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.icon, fill: 1),
                      label: item.label,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            () => showCommandSearch(context, ref),
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            () => showCommandSearch(context, ref),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              _NavPanel(
                user: user,
                items: items,
                location: location,
                width: 292,
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(
                      unread: unread,
                      onNotifications: () => _openNotifications(context, ref),
                    ),
                    Expanded(child: widget.child),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _titleFor(String location, List<NavItem> items) {
    if (location.startsWith('/students/')) return 'Student';
    return items
            .where((item) => item.path == location)
            .map((item) => item.label)
            .firstOrNull ??
        'Atrium';
  }

  void _openNotifications(BuildContext context, WidgetRef ref) {
    final user = ref.read(authProvider).user!;
    final notes = CampusAccess.notifications(
      ref.read(campusRepositoryProvider),
      user,
    );
    ref
        .read(campusTickProvider.notifier)
        .mutate(
          (repo) => repo.markNotificationsRead(notes.map((note) => note.id)),
        );

    final panel = _NotificationsPanel(notes: notes);
    if (Breakpoints.isCompact(context)) {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder:
            (context) => SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.72,
              child: panel,
            ),
      );
      return;
    }

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Notifications',
      barrierColor: Colors.black.withValues(alpha: 0.28),
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 72, 24, 24),
            child: Material(
              color:
                  Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkCard
                      : Colors.white,
              elevation: 12,
              shadowColor: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(width: 400, height: 520, child: panel),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, -0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _NotificationsPanel extends StatelessWidget {
  const _NotificationsPanel({required this.notes});

  final List<CampusNotification> notes;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notes.isEmpty
                          ? 'You are all caught up.'
                          : '${notes.length} campus updates',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
        ),
        Divider(height: 1, color: dark ? AppColors.darkLine : AppColors.line),
        Expanded(
          child:
              notes.isEmpty
                  ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: EmptyState(
                      title: 'No notifications',
                      message:
                          'New attendance, fee, and notice alerts will land here.',
                      icon: AppIcons.notifications,
                    ),
                  )
                  : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                    itemCount: notes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      final style = _styleFor(note.title);
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(context);
                            final title = note.title.toLowerCase();
                            if (title.contains('fee')) {
                              context.go('/fees');
                            } else if (title.contains('library')) {
                              context.go('/library');
                            } else if (title.contains('attendance')) {
                              context.go('/attendance');
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: style.$2.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    style.$1,
                                    size: 20,
                                    color: style.$2,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note.title,
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        note.body,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: AppColors.muted),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${Formatters.day(note.at)} · ${Formatters.time(note.at)}',
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
        ),
      ],
    );
  }

  (IconData, Color) _styleFor(String title) {
    final value = title.toLowerCase();
    if (value.contains('fee')) return (AppIcons.fees, AppColors.copper);
    if (value.contains('library')) return (AppIcons.library, AppColors.sage);
    if (value.contains('attendance')) {
      return (AppIcons.attendance, AppColors.navy);
    }
    return (AppIcons.notifications, AppColors.navy);
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.unread, required this.onNotifications});

  final int unread;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user!;
    final dark = ref.watch(darkModeProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${CampusStore.institution} · ${CampusStore.academicYear}',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
            ),
          ),
          const SearchLaunchButton(expanded: true),
          const SizedBox(width: 12),
          IconButton(
            tooltip: dark ? 'Light mode' : 'Dark mode',
            onPressed: () => ref.read(darkModeProvider.notifier).toggle(),
            icon: Icon(dark ? AppIcons.lightMode : AppIcons.darkMode),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotifications,
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(AppIcons.notifications),
            ),
          ),
          const SizedBox(width: 8),
          InitialsAvatar(name: user.name),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: Theme.of(context).textTheme.titleSmall),
              Text(
                user.role.label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(AppIcons.logout),
          ),
        ],
      ),
    );
  }
}

class _NavPanel extends ConsumerWidget {
  const _NavPanel({
    required this.user,
    required this.items,
    required this.location,
    this.width,
    this.closeOnNavigate = false,
    this.floating = false,
    this.onCloseDrawer,
  });

  final AppUser user;
  final List<NavItem> items;
  final String location;
  final double? width;
  final bool closeOnNavigate;
  final bool floating;
  final VoidCallback? onCloseDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final groups = <String, List<NavItem>>{};
    for (final item in items.where((item) => item.path != '/settings')) {
      groups.putIfAbsent(item.group, () => []).add(item);
    }
    final surface = dark ? AppColors.darkCard : Colors.white;
    final line = dark ? AppColors.darkLine : AppColors.line;

    return Container(
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: surface,
        border: floating ? null : Border(right: BorderSide(color: line)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Atrium',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: dark ? AppColors.darkBg : AppColors.paper,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        InitialsAvatar(name: user.name, size: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                user.role.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                children: [
                  for (final entry in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
                      child: Text(
                        entry.key,
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(letterSpacing: 0.4),
                      ),
                    ),
                    for (final item in entry.value)
                      _NavTile(
                        item: item,
                        selected:
                            item.path == '/'
                                ? location == '/'
                                : location == item.path ||
                                    location.startsWith('${item.path}/'),
                        closeOnNavigate: closeOnNavigate,
                        onCloseDrawer: onCloseDrawer,
                      ),
                  ],
                ],
              ),
            ),
            Divider(
              height: 1,
              color: dark ? AppColors.darkLine : AppColors.line,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                children: [
                  _NavTile(
                    item: const NavItem(
                      path: '/settings',
                      label: 'Settings',
                      icon: AppIcons.settings,
                      group: 'Insights',
                      roles: {},
                    ),
                    selected: location == '/settings',
                    closeOnNavigate: closeOnNavigate,
                    onCloseDrawer: onCloseDrawer,
                  ),
                  _FooterAction(
                    icon: AppIcons.logout,
                    label: 'Sign out',
                    onTap: () async {
                      onCloseDrawer?.call();
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go('/login');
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

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    this.closeOnNavigate = false,
    this.onCloseDrawer,
  });

  final NavItem item;
  final bool selected;
  final bool closeOnNavigate;
  final VoidCallback? onCloseDrawer;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedFill =
        dark
            ? AppColors.copper.withValues(alpha: 0.18)
            : AppColors.navy.withValues(alpha: 0.08);
    final selectedFg = dark ? AppColors.copper : AppColors.navy;
    final idleFg = dark ? Colors.white70 : AppColors.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? selectedFill : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (closeOnNavigate) {
              onCloseDrawer?.call();
            }
            context.go(item.path);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 22,
                  fill: selected ? 1 : 0,
                  color: selected ? selectedFg : idleFg,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: selected ? selectedFg : idleFg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.danger),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(color: AppColors.danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
