import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

export 'page_skeletons.dart';

/// Shared shimmer clock so every bone on a page sweeps in sync.
class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  static AppShimmerScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppShimmerScope>();
  }

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );
    if (widget.enabled) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant AppShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.enabled && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppShimmerScope(
      animation: _controller,
      enabled: widget.enabled,
      base: dark ? const Color(0xFF223044) : const Color(0xFFDDD4C6),
      highlight: dark ? const Color(0xFF5A7190) : const Color(0xFFFFFFFF),
      child: RepaintBoundary(child: widget.child),
    );
  }
}

class AppShimmerScope extends InheritedWidget {
  const AppShimmerScope({
    super.key,
    required this.animation,
    required this.enabled,
    required this.base,
    required this.highlight,
    required super.child,
  });

  final Animation<double> animation;
  final bool enabled;
  final Color base;
  final Color highlight;

  @override
  bool updateShouldNotify(AppShimmerScope oldWidget) {
    return animation != oldWidget.animation ||
        enabled != oldWidget.enabled ||
        base != oldWidget.base ||
        highlight != oldWidget.highlight;
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 10,
    this.margin,
  });

  final double? width;
  final double height;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final scope = AppShimmer.maybeOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = scope?.base ?? (dark ? AppColors.darkLine : AppColors.line);
    final shimmering = scope != null && scope.enabled;

    final bone = SizedBox(
      width: width,
      height: height,
      child:
          shimmering
              ? CustomPaint(
                painter: _ShimmerBonePainter(
                  animation: scope.animation,
                  base: base,
                  highlight: scope.highlight,
                  radius: radius,
                ),
              )
              : DecoratedBox(
                decoration: BoxDecoration(
                  color: base,
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
    );

    if (margin == null) return bone;
    return Padding(padding: margin!, child: bone);
  }
}

class _ShimmerBonePainter extends CustomPainter {
  _ShimmerBonePainter({
    required this.animation,
    required this.base,
    required this.highlight,
    required this.radius,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color base;
  final Color highlight;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(rrect, Paint()..color = base);

    final band = size.width * 0.55;
    final dx = ((animation.value * 2.8) - 1.4) * size.width;
    final highlightRect = Rect.fromLTWH(dx, 0, band, size.height);
    canvas
      ..save()
      ..clipRRect(rrect)
      ..drawRect(
        highlightRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              highlight.withValues(alpha: 0),
              highlight.withValues(alpha: 0.95),
              highlight.withValues(alpha: 0),
            ],
          ).createShader(highlightRect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _ShimmerBonePainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.base != base ||
        oldDelegate.highlight != highlight ||
        oldDelegate.radius != radius;
  }
}

class SkeletonLine extends StatelessWidget {
  const SkeletonLine({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: width, height: height, radius: radius);
  }
}

class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: size, height: size, radius: size / 2);
  }
}

class SkeletonChip extends StatelessWidget {
  const SkeletonChip({super.key, this.width = 84});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: width, height: 34, radius: 20);
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Card(child: Padding(padding: padding, child: child)),
    );
  }
}

class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({
    super.key,
    this.showAvatar = true,
    this.showTrailing = true,
    this.lines = 2,
  });

  final bool showAvatar;
  final bool showTrailing;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      child: Row(
        children: [
          if (showAvatar) ...[
            const SkeletonCircle(),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLine(width: 168, height: 14),
                if (lines > 1) ...[
                  const SizedBox(height: 8),
                  const SkeletonLine(width: 220, height: 11),
                ],
                if (lines > 2) ...[
                  const SizedBox(height: 8),
                  const SkeletonLine(width: 140, height: 11),
                ],
              ],
            ),
          ),
          if (showTrailing) ...[
            const SizedBox(width: 12),
            const SkeletonChip(width: 58),
          ],
        ],
      ),
    );
  }
}

class SkeletonMetricStrip extends StatelessWidget {
  const SkeletonMetricStrip({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < count; i++)
          const SkeletonBox(width: 118, height: 62, radius: 16),
      ],
    );
  }
}

class SkeletonFilterRow extends StatelessWidget {
  const SkeletonFilterRow({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < count; i++)
          SkeletonChip(width: 72.0 + (i % 3) * 18),
      ],
    );
  }
}

class SkeletonKpiGrid extends StatelessWidget {
  const SkeletonKpiGrid({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 780 ? 4 : 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(
                width: (constraints.maxWidth - (12 * (columns - 1))) / columns,
                child: const SkeletonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 42, height: 42, radius: 12),
                      SizedBox(height: 16),
                      SkeletonLine(width: 72, height: 22),
                      SizedBox(height: 8),
                      SkeletonLine(width: 110, height: 12),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class PageRevealCache {
  PageRevealCache._();

  static final Set<String> _ready = <String>{};

  static bool isReady(String path) => _ready.contains(path);

  static void mark(String path) => _ready.add(path);

  @visibleForTesting
  static void reset() => _ready.clear();
}

class PageSkeletonGate extends StatefulWidget {
  const PageSkeletonGate({
    super.key,
    required this.path,
    required this.skeleton,
    required this.child,
    this.duration = const Duration(milliseconds: 860),
  });

  final String path;
  final Widget skeleton;
  final Widget child;
  final Duration duration;

  @override
  State<PageSkeletonGate> createState() => PageSkeletonGateState();
}

class PageSkeletonGateState extends State<PageSkeletonGate> {
  Timer? _timer;
  Completer<void>? _replay;
  late bool _ready;

  @override
  void initState() {
    super.initState();
    _ready = PageRevealCache.isReady(widget.path);
    if (!_ready) _scheduleReveal();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && !_ready) {
      _finishReveal();
    }
  }

  @override
  void didUpdateWidget(covariant PageSkeletonGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _timer?.cancel();
      if (_replay != null && !_replay!.isCompleted) _replay!.complete();
      _ready = PageRevealCache.isReady(widget.path);
      if (!_ready) _scheduleReveal();
    }
  }

  Future<void> replay() {
    _timer?.cancel();
    _replay?.complete();
    final completer = Completer<void>();
    _replay = completer;
    if (mounted) setState(() => _ready = false);
    _timer = Timer(widget.duration, () {
      _finishReveal();
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  void _scheduleReveal() {
    _timer = Timer(widget.duration, _finishReveal);
  }

  void _finishReveal() {
    _timer?.cancel();
    PageRevealCache.mark(widget.path);
    if (!mounted) {
      _ready = true;
      return;
    }
    if (_ready) return;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_replay != null && !_replay!.isCompleted) _replay!.complete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child:
          _ready
              ? KeyedSubtree(
                key: const ValueKey('page-content'),
                child: widget.child,
              )
              : KeyedSubtree(
                key: const ValueKey('page-skeleton'),
                child: Semantics(
                  label: 'Loading',
                  child: AppShimmer(child: widget.skeleton),
                ),
              ),
    );
  }
}
