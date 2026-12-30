import 'package:flutter/material.dart';

import 'floating_capsule_nav_bar.dart';

class CapsuleNavScaffold extends StatefulWidget {
  const CapsuleNavScaffold({
    super.key,
    required this.body,
    required this.currentIndex,
    required this.onChanged,
    required this.items,
  });

  final Widget body;
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final List<CapsuleNavItem> items;

  @override
  State<CapsuleNavScaffold> createState() => _CapsuleNavScaffoldState();
}

class _CapsuleNavScaffoldState extends State<CapsuleNavScaffold> {
  bool _collapsed = false;

  static const double _deadZone = 2;

  @override
  void didUpdateWidget(CapsuleNavScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _collapsed = false;
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    final metrics = notification.metrics;
    final delta = notification is ScrollUpdateNotification
        ? notification.scrollDelta ?? 0.0
        : 0.0;

    if (metrics.pixels <= metrics.minScrollExtent) {
      _setCollapsed(false);
    } else if (delta > _deadZone) {
      _setCollapsed(true);
    } else if (delta < -_deadZone) {
      _setCollapsed(false);
    }
    return false;
  }

  void _setCollapsed(bool value) {
    if (_collapsed == value) return;
    setState(() => _collapsed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: widget.body,
      ),
      bottomNavigationBar: FloatingCapsuleNavBar(
        currentIndex: widget.currentIndex,
        onChanged: widget.onChanged,
        items: widget.items,
        collapsed: _collapsed,
        onExpandRequested: () => _setCollapsed(false),
      ),
    );
  }
}
