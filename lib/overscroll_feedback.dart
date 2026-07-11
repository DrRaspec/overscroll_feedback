import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef ReachLimitItemBuilder<T> = Widget Function(
    BuildContext context, T item, int index);
typedef ReachLimitBuilder = Widget Function(
    BuildContext context, double revealProgress);
typedef ReachLimitHoldCallback = void Function(double pullDistance);
typedef ReachLimitHapticCallback = FutureOr<void> Function(double pullDistance);

enum OverscrollFeedbackPosition { start, end, both }

enum _ReachLimitEdge { start, end }

class OverscrollFeedback<T> extends StatelessWidget {
  const OverscrollFeedback({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.reachLimitWidget,
    this.reachLimitBuilder,
    this.startReachLimitWidget,
    this.startReachLimitBuilder,
    this.position = OverscrollFeedbackPosition.end,
    this.isHorizontal = false,
    this.height,
    this.width,
    this.offset,
    this.reachLimitExtent,
    this.revealStartDistance = 42,
    this.revealEndDistance = 126,
    this.hapticTriggerDistance = 138,
    this.hapticsEnabled = true,
    this.hapticFeedback,
    this.hapticInterval = const Duration(milliseconds: 180),
    this.holdTriggerDistance,
    this.holdInterval = const Duration(milliseconds: 300),
    this.onReachLimit,
    this.onReachLimitHold,
  })  : itemCount = null,
        indexedItemBuilder = null,
        assert(
          reachLimitWidget != null ||
              reachLimitBuilder != null ||
              startReachLimitWidget != null ||
              startReachLimitBuilder != null,
          'A reach limit widget or builder is required',
        ),
        assert(
          !isHorizontal || height != null,
          'height is required when isHorizontal is true',
        );

  const OverscrollFeedback.builder({
    super.key,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    this.reachLimitWidget,
    this.reachLimitBuilder,
    this.startReachLimitWidget,
    this.startReachLimitBuilder,
    this.position = OverscrollFeedbackPosition.end,
    this.isHorizontal = false,
    this.height,
    this.width,
    this.offset,
    this.reachLimitExtent,
    this.revealStartDistance = 42,
    this.revealEndDistance = 126,
    this.hapticTriggerDistance = 138,
    this.hapticsEnabled = true,
    this.hapticFeedback,
    this.hapticInterval = const Duration(milliseconds: 180),
    this.holdTriggerDistance,
    this.holdInterval = const Duration(milliseconds: 300),
    this.onReachLimit,
    this.onReachLimitHold,
  })  : items = null,
        itemBuilder = null,
        itemCount = itemCount,
        indexedItemBuilder = itemBuilder,
        assert(itemCount >= 0, 'itemCount must be greater than or equal to 0'),
        assert(
          reachLimitWidget != null ||
              reachLimitBuilder != null ||
              startReachLimitWidget != null ||
              startReachLimitBuilder != null,
          'A reach limit widget or builder is required',
        ),
        assert(
          !isHorizontal || height != null,
          'height is required when isHorizontal is true',
        );

  static OverscrollFeedback<String> strings({
    Key? key,
    required List<String> messages,
    Widget? reachLimitWidget,
    ReachLimitBuilder? reachLimitBuilder,
    Widget? startReachLimitWidget,
    ReachLimitBuilder? startReachLimitBuilder,
    OverscrollFeedbackPosition position = OverscrollFeedbackPosition.end,
    bool isHorizontal = false,
    double? height,
    double? width,
    double? itemWidth,
    double? itemHeight,
    EdgeInsets? padding,
    BorderRadius? borderRadius,
    Color? itemColor,
    Offset? offset,
    double? reachLimitExtent,
    double revealStartDistance = 42,
    double revealEndDistance = 126,
    double hapticTriggerDistance = 138,
    bool hapticsEnabled = true,
    ReachLimitHapticCallback? hapticFeedback,
    Duration hapticInterval = const Duration(milliseconds: 180),
    double? holdTriggerDistance,
    Duration holdInterval = const Duration(milliseconds: 300),
    VoidCallback? onReachLimit,
    ReachLimitHoldCallback? onReachLimitHold,
  }) {
    assert(
      reachLimitWidget != null ||
          reachLimitBuilder != null ||
          startReachLimitWidget != null ||
          startReachLimitBuilder != null,
      'A reach limit widget or builder is required',
    );

    return OverscrollFeedback<String>(
      key: key,
      items: messages,
      isHorizontal: isHorizontal,
      height: height,
      width: width,
      offset: offset,
      reachLimitExtent: reachLimitExtent,
      revealStartDistance: revealStartDistance,
      revealEndDistance: revealEndDistance,
      hapticTriggerDistance: hapticTriggerDistance,
      hapticsEnabled: hapticsEnabled,
      hapticFeedback: hapticFeedback,
      hapticInterval: hapticInterval,
      holdTriggerDistance: holdTriggerDistance,
      holdInterval: holdInterval,
      onReachLimit: onReachLimit,
      onReachLimitHold: onReachLimitHold,
      reachLimitWidget: reachLimitWidget,
      reachLimitBuilder: reachLimitBuilder,
      startReachLimitWidget: startReachLimitWidget,
      startReachLimitBuilder: startReachLimitBuilder,
      position: position,
      itemBuilder: (context, message, index) {
        final isLastMessage = index == messages.length - 1;
        final bottomMargin = !isHorizontal && !isLastMessage ? 12.0 : 0.0;
        final leftMargin = isHorizontal ? 12.0 : 0.0;

        return Container(
          height: itemHeight ?? (isHorizontal ? null : 64),
          width: itemWidth ?? (isHorizontal ? 200 : double.infinity),
          margin: EdgeInsets.only(bottom: bottomMargin, left: leftMargin),
          padding: padding ?? const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: itemColor ?? Colors.grey.shade200,
            borderRadius: borderRadius ?? BorderRadius.circular(16),
          ),
          child: Text(message),
        );
      },
    );
  }

  final bool isHorizontal;
  final double? height;
  final double? width;
  final Offset? offset;
  final double? reachLimitExtent;
  final double revealStartDistance;
  final double revealEndDistance;
  final double hapticTriggerDistance;
  final bool hapticsEnabled;
  final ReachLimitHapticCallback? hapticFeedback;
  final Duration hapticInterval;
  final double? holdTriggerDistance;
  final Duration holdInterval;
  final VoidCallback? onReachLimit;
  final ReachLimitHoldCallback? onReachLimitHold;
  final List<T>? items;
  final ReachLimitItemBuilder<T>? itemBuilder;
  final int? itemCount;
  final IndexedWidgetBuilder? indexedItemBuilder;
  final Widget? reachLimitWidget;
  final ReachLimitBuilder? reachLimitBuilder;
  final Widget? startReachLimitWidget;
  final ReachLimitBuilder? startReachLimitBuilder;
  final OverscrollFeedbackPosition position;

  @override
  Widget build(BuildContext context) {
    final axis = isHorizontal ? Axis.horizontal : Axis.vertical;
    final lazyItemBuilder = indexedItemBuilder;
    final listItems = items;
    final listItemBuilder = itemBuilder;

    return ReachLimitListView<T>.builder(
      itemCount: itemCount ?? listItems!.length,
      height: height,
      width: width,
      scrollDirection: axis,
      reachLimitExtent: reachLimitExtent ?? (isHorizontal ? 122 : 64),
      reachLimitOffset:
          offset ?? (isHorizontal ? const Offset(32, 0) : const Offset(0, 28)),
      revealStartDistance: revealStartDistance,
      revealEndDistance: revealEndDistance,
      hapticTriggerDistance: hapticTriggerDistance,
      hapticsEnabled: hapticsEnabled,
      hapticFeedback: hapticFeedback,
      hapticInterval: hapticInterval,
      holdTriggerDistance: holdTriggerDistance,
      holdInterval: holdInterval,
      onReachLimit: onReachLimit,
      onReachLimitHold: onReachLimitHold,
      padding: const EdgeInsets.all(16),
      position: position,
      itemBuilder: lazyItemBuilder ??
          (context, index) {
            return listItemBuilder!(context, listItems![index], index);
          },
      reachLimitBuilder: reachLimitBuilder ??
          startReachLimitBuilder ??
          (context, revealProgress) {
            return reachLimitWidget ?? startReachLimitWidget!;
          },
      startReachLimitBuilder: startReachLimitBuilder ??
          reachLimitBuilder ??
          (context, revealProgress) {
            return startReachLimitWidget ?? reachLimitWidget!;
          },
    );
  }
}

class ReachLimitListView<T> extends StatefulWidget {
  const ReachLimitListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.reachLimitBuilder,
    ReachLimitBuilder? startReachLimitBuilder,
    this.controller,
    this.position = OverscrollFeedbackPosition.end,
    this.scrollDirection = Axis.vertical,
    this.physics = const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    this.padding,
    this.height,
    this.width,
    this.reachLimitExtent = 64,
    this.reachLimitOffset = const Offset(0, 28),
    this.revealStartDistance = 42,
    this.revealEndDistance = 126,
    this.hapticTriggerDistance = 138,
    this.hapticsEnabled = true,
    this.hapticFeedback,
    this.hapticInterval = const Duration(milliseconds: 180),
    this.scrollClipBehavior = Clip.none,
    this.holdTriggerDistance,
    this.holdInterval = const Duration(milliseconds: 300),
    this.onReachLimit,
    this.onReachLimitHold,
  })  : startReachLimitBuilder = startReachLimitBuilder ?? reachLimitBuilder,
        itemCount = null,
        indexedItemBuilder = null,
        assert(
          revealEndDistance > revealStartDistance,
          'revealEndDistance must be greater than revealStartDistance',
        ),
        assert(
          hapticTriggerDistance >= revealStartDistance,
          'hapticTriggerDistance should be at or after revealStartDistance',
        ),
        assert(
          hapticInterval > Duration.zero,
          'hapticInterval must be greater than zero',
        ),
        assert(
          holdInterval > Duration.zero,
          'holdInterval must be greater than zero',
        );

  const ReachLimitListView.builder({
    super.key,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
    required this.reachLimitBuilder,
    ReachLimitBuilder? startReachLimitBuilder,
    this.controller,
    this.position = OverscrollFeedbackPosition.end,
    this.scrollDirection = Axis.vertical,
    this.physics = const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    ),
    this.padding,
    this.height,
    this.width,
    this.reachLimitExtent = 64,
    this.reachLimitOffset = const Offset(0, 28),
    this.revealStartDistance = 42,
    this.revealEndDistance = 126,
    this.hapticTriggerDistance = 138,
    this.hapticsEnabled = true,
    this.hapticFeedback,
    this.hapticInterval = const Duration(milliseconds: 180),
    this.scrollClipBehavior = Clip.none,
    this.holdTriggerDistance,
    this.holdInterval = const Duration(milliseconds: 300),
    this.onReachLimit,
    this.onReachLimitHold,
  })  : startReachLimitBuilder = startReachLimitBuilder ?? reachLimitBuilder,
        items = null,
        itemBuilder = null,
        itemCount = itemCount,
        indexedItemBuilder = itemBuilder,
        assert(itemCount >= 0, 'itemCount must be greater than or equal to 0'),
        assert(
          revealEndDistance > revealStartDistance,
          'revealEndDistance must be greater than revealStartDistance',
        ),
        assert(
          hapticTriggerDistance >= revealStartDistance,
          'hapticTriggerDistance should be at or after revealStartDistance',
        ),
        assert(
          hapticInterval > Duration.zero,
          'hapticInterval must be greater than zero',
        ),
        assert(
          holdInterval > Duration.zero,
          'holdInterval must be greater than zero',
        );

  final List<T>? items;
  final ReachLimitItemBuilder<T>? itemBuilder;
  final int? itemCount;
  final IndexedWidgetBuilder? indexedItemBuilder;
  final ReachLimitBuilder reachLimitBuilder;
  final ReachLimitBuilder startReachLimitBuilder;
  final ScrollController? controller;
  final OverscrollFeedbackPosition position;
  final Axis scrollDirection;
  final ScrollPhysics physics;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double reachLimitExtent;
  final Offset reachLimitOffset;
  final double revealStartDistance;
  final double revealEndDistance;
  final double hapticTriggerDistance;
  final bool hapticsEnabled;
  final ReachLimitHapticCallback? hapticFeedback;
  final Duration hapticInterval;
  final Clip scrollClipBehavior;
  final double? holdTriggerDistance;
  final Duration holdInterval;
  final VoidCallback? onReachLimit;
  final ReachLimitHoldCallback? onReachLimitHold;

  @override
  State<ReachLimitListView<T>> createState() => _ReachLimitListViewState<T>();
}

class _ReachLimitListViewState<T> extends State<ReachLimitListView<T>> {
  late final ScrollController _ownedController;
  Timer? _hapticTimer;
  Timer? _holdTimer;

  bool _didTriggerHaptic = false;
  bool _didTriggerReachLimit = false;
  double _pullDistance = 0;
  double _revealProgress = 0;
  _ReachLimitEdge? _activeEdge;

  ScrollController get _controller => widget.controller ?? _ownedController;
  bool get _isHorizontal => widget.scrollDirection == Axis.horizontal;
  int get _itemCount => widget.itemCount ?? widget.items!.length;
  bool get _canRevealStart =>
      widget.position == OverscrollFeedbackPosition.start ||
      widget.position == OverscrollFeedbackPosition.both;
  bool get _canRevealEnd =>
      widget.position == OverscrollFeedbackPosition.end ||
      widget.position == OverscrollFeedbackPosition.both;

  @override
  void initState() {
    super.initState();
    _ownedController = ScrollController();
  }

  @override
  void dispose() {
    _stopHapticLoop();
    _stopHoldLoop();
    if (widget.controller == null) {
      _ownedController.dispose();
    }
    super.dispose();
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != widget.scrollDirection) {
      return false;
    }

    if (notification is OverscrollNotification) {
      _addPullDistance(notification.metrics, notification.overscroll);
    }

    if (notification is ScrollUpdateNotification) {
      _handleScrollUpdate(notification);
    }

    if (notification is ScrollEndNotification) {
      _resetPull();
    }

    return false;
  }

  void _handleScrollUpdate(ScrollUpdateNotification notification) {
    if (notification.dragDetails == null) return;

    final metrics = notification.metrics;
    final endStretch = metrics.pixels - metrics.maxScrollExtent;
    final startStretch = metrics.minScrollExtent - metrics.pixels;

    if (_canRevealEnd && endStretch > 0) {
      _setPullDistance(endStretch, _ReachLimitEdge.end);
      return;
    }

    if (_canRevealStart && startStretch > 0) {
      _setPullDistance(startStretch, _ReachLimitEdge.start);
      return;
    }

    if (_pullDistance > 0) {
      _setPullDistance(0);
    }
  }

  void _addPullDistance(ScrollMetrics metrics, double distance) {
    if (_canRevealEnd && distance > 0 && _isAtEnd(metrics)) {
      _setPullDistance(_pullDistance + distance, _ReachLimitEdge.end);
      return;
    }

    if (_canRevealStart && distance < 0 && _isAtStart(metrics)) {
      _setPullDistance(_pullDistance + distance.abs(), _ReachLimitEdge.start);
    }
  }

  void _setPullDistance(double distance, [_ReachLimitEdge? edge]) {
    final nextDistance = distance.clamp(0.0, double.infinity).toDouble();
    final nextReveal = _calculateReveal(nextDistance);
    final nextEdge = nextDistance > 0 ? edge ?? _activeEdge : null;

    final shouldRebuild = (nextReveal - _revealProgress).abs() > 0.01 ||
        (nextDistance == 0 && _pullDistance != 0) ||
        nextEdge != _activeEdge;

    if (shouldRebuild) {
      setState(() {
        _pullDistance = nextDistance;
        _revealProgress = nextReveal;
        _activeEdge = nextEdge;
      });
    } else {
      _pullDistance = nextDistance;
      _activeEdge = nextEdge;
    }

    _syncHaptics(nextDistance);
    _syncHoldCallback(nextDistance);
  }

  double _calculateReveal(double distance) {
    return ((distance - widget.revealStartDistance) /
            (widget.revealEndDistance - widget.revealStartDistance))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  bool _isAtEnd(ScrollMetrics metrics) {
    return metrics.pixels >= metrics.maxScrollExtent;
  }

  bool _isAtStart(ScrollMetrics metrics) {
    return metrics.pixels <= metrics.minScrollExtent;
  }

  void _syncHaptics(double distance) {
    if (!widget.hapticsEnabled || distance < widget.hapticTriggerDistance) {
      _didTriggerHaptic = false;
      _stopHapticLoop();
      return;
    }

    if (_didTriggerHaptic) return;

    _didTriggerHaptic = true;
    _triggerReachLimitOnce();
    _startHapticLoop();
  }

  void _syncHoldCallback(double distance) {
    final holdCallback = widget.onReachLimitHold;
    final triggerDistance =
        widget.holdTriggerDistance ?? widget.hapticTriggerDistance;

    if (holdCallback == null || distance < triggerDistance) {
      _stopHoldLoop();
      return;
    }

    if (_holdTimer != null) return;

    _triggerReachLimitOnce();
    holdCallback(distance);
    _holdTimer = Timer.periodic(widget.holdInterval, (_) {
      holdCallback(_pullDistance);
    });
  }

  void _triggerReachLimitOnce() {
    if (_didTriggerReachLimit) return;

    _didTriggerReachLimit = true;
    widget.onReachLimit?.call();
  }

  void _startHapticLoop() {
    if (_hapticTimer != null) return;

    _sendHapticFeedback();
    _hapticTimer = Timer.periodic(widget.hapticInterval, (_) {
      _sendHapticFeedback();
    });
  }

  void _sendHapticFeedback() {
    final hapticFeedback = widget.hapticFeedback;

    if (hapticFeedback == null) {
      unawaited(HapticFeedback.vibrate());
      return;
    }

    final result = hapticFeedback(_pullDistance);
    if (result is Future<void>) {
      unawaited(result);
    }
  }

  void _stopHapticLoop() {
    _hapticTimer?.cancel();
    _hapticTimer = null;
  }

  void _stopHoldLoop() {
    _holdTimer?.cancel();
    _holdTimer = null;
  }

  void _resetPull() {
    _stopHapticLoop();
    _stopHoldLoop();
    _didTriggerHaptic = false;
    _didTriggerReachLimit = false;
    _pullDistance = 0;
    _activeEdge = null;

    if (_revealProgress > 0) {
      setState(() {
        _revealProgress = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerUp: (_) => _resetPull(),
      onPointerCancel: (_) => _resetPull(),
      child: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: SizedBox(
          height: widget.height,
          width: widget.width,
          child: ListView.builder(
            controller: _controller,
            scrollDirection: widget.scrollDirection,
            physics: widget.physics,
            clipBehavior: widget.scrollClipBehavior,
            padding: widget.padding,
            itemCount: _itemCount,
            itemBuilder: _buildItem,
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final indexedItemBuilder = widget.indexedItemBuilder;
    final item = indexedItemBuilder != null
        ? indexedItemBuilder(context, index)
        : widget.itemBuilder!(context, widget.items![index], index);
    final isFirstItem = index == 0;
    final isLastItem = index == _itemCount - 1;
    final shouldShowStart = isFirstItem &&
        _activeEdge == _ReachLimitEdge.start &&
        _revealProgress > 0;
    final shouldShowEnd =
        isLastItem && _activeEdge == _ReachLimitEdge.end && _revealProgress > 0;

    if (!shouldShowStart && !shouldShowEnd) return _wrapListItem(item);

    return _wrapListItem(
      Stack(
        clipBehavior: Clip.none,
        children: [
          item,
          if (shouldShowStart)
            _ReachLimitIndicator(
              edge: _ReachLimitEdge.start,
              isHorizontal: _isHorizontal,
              extent: widget.reachLimitExtent,
              progress: _revealProgress,
              offset: widget.reachLimitOffset,
              child: widget.startReachLimitBuilder(context, _revealProgress),
            ),
          if (shouldShowEnd)
            _ReachLimitIndicator(
              edge: _ReachLimitEdge.end,
              isHorizontal: _isHorizontal,
              extent: widget.reachLimitExtent,
              progress: _revealProgress,
              offset: widget.reachLimitOffset,
              child: widget.reachLimitBuilder(context, _revealProgress),
            ),
        ],
      ),
    );
  }

  Widget _wrapListItem(Widget child) {
    return Align(alignment: Alignment.center, child: child);
  }
}

class _ReachLimitIndicator extends StatelessWidget {
  const _ReachLimitIndicator({
    required this.edge,
    required this.isHorizontal,
    required this.extent,
    required this.progress,
    required this.offset,
    required this.child,
  });

  final _ReachLimitEdge edge;
  final bool isHorizontal;
  final double extent;
  final double progress;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final easedProgress = Curves.easeOutCubic.transform(progress);
    final direction = edge == _ReachLimitEdge.start ? -1.0 : 1.0;
    final revealOffset = Offset(
      offset.dx * direction * (1 - easedProgress),
      offset.dy * direction * (1 - easedProgress),
    );

    final revealedChild = SizedBox(
      width: isHorizontal ? extent : null,
      height: isHorizontal ? null : extent,
      child: Transform.translate(
        offset: revealOffset,
        child: Opacity(opacity: easedProgress, child: child),
      ),
    );

    if (isHorizontal) {
      return Positioned(
        top: 0,
        left: edge == _ReachLimitEdge.start ? -extent : null,
        right: edge == _ReachLimitEdge.end ? -extent : null,
        bottom: 0,
        child: IgnorePointer(child: revealedChild),
      );
    }

    return Positioned(
      left: 0,
      right: 0,
      top: edge == _ReachLimitEdge.start ? -extent : null,
      bottom: edge == _ReachLimitEdge.end ? -extent : null,
      child: IgnorePointer(child: revealedChild),
    );
  }
}
