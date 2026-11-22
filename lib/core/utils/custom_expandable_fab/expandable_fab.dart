import 'package:app_test/core/constants/app_design.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/app_sizes.dart';

class ExpandableFab extends StatefulWidget {
  const ExpandableFab(
      {super.key, required this.children, required this.distance, this.onBeforeOpen});

  final List<Widget> children;
  final double distance;

  /// Runs when the closed button is tapped. The buttons open only when it returns true
  /// (e.g. a "for myself / on behalf" choice that may do something else instead).
  final Future<bool> Function()? onBeforeOpen;

  @override
  ExpandableFabState createState() => ExpandableFabState();
}

class ExpandableFabState extends State<ExpandableFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  bool _open = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        value: _open ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        vsync: this);

    _expandAnimation = CurvedAnimation(
        parent: _controller,
        curve: Curves.fastOutSlowIn,
        reverseCurve: Curves.easeOutQuad);
  }

  void _toggle() {
    setState(() {
      _open = !_open;
      if (_open) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  Future<void> _onMainPressed() async {
    if (!_open && widget.onBeforeOpen != null) {
      final open = await widget.onBeforeOpen!();
      if (!open || !mounted) return;
    }
    _toggle();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          _tapToClose(),
          ..._buildExpandableFabButton(),
          _tapToOpen(),
        ],
      ),
    );
  }

  Widget _tapToClose() {
    return SizedBox(
      height: AppSizes.s55,
      width: AppSizes.s55,
      child: Center(
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          elevation: AppElevation.raised,
          child: InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.s8),
              child: Icon(
                Icons.close,
                color: Color(AppColors.secondaryButton),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tapToOpen() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      transformAlignment: Alignment.center,
      transform:
      Matrix4.diagonal3Values(_open ? 0.7 : 1.0, _open ? 0.7 : 1.0, 1.0),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: _open ? 0.0 : 1.0,
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 250),
        child: FloatingActionButton(
          heroTag: 'expandable_fab_main',
          backgroundColor: Color(AppColors.buttons),
          onPressed: _onMainPressed,
          child: Center(
            child: Image.asset(
              AppImages.fingetprintFloatingActionButtonIcon,
              color: Colors.white,
              width: AppSizes.s28,
              height: AppSizes.s28,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildExpandableFabButton() {
    final List<Widget> children = <Widget>[];
    final count = widget.children.length;
    if (count == 0) return children;

    if (count == 1) {
      children.add(_ExpandableFab(
        directionDegrees: 0.0,
        maxDistance: AppSizes.s30 * 2.5,
        progress: _expandAnimation,
        child: widget.children[0],
      ));
      return children;
    }

    // Order compactly from bottom (0 deg) towards top (up to 90 deg) without wide gaps
    final double effectiveDistance = count == 2
        ? AppSizes.s30 * 2.8
        : (count == 3 ? AppSizes.s30 * 3.3 : widget.distance);

    final double step = count == 2
        ? 35.0
        : (count == 3 ? 32.0 : (AppSizes.s90 / (count - 1)));

    for (var i = 0, angleInDegrees = 0.0;
        i < count;
        i++, angleInDegrees += step) {
      children.add(_ExpandableFab(
          directionDegrees: angleInDegrees,
          maxDistance: effectiveDistance,
          progress: _expandAnimation,
          child: widget.children[i]));
    }

    return children;
  }
}

class _ExpandableFab extends StatelessWidget {
  const _ExpandableFab(
      {required this.directionDegrees,
        required this.maxDistance,
        required this.progress,
        required this.child});

  final double directionDegrees;
  final double maxDistance;
  final Animation<double>? progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress!,
      builder: (context, child) {
        final offset = Offset.fromDirection(
            directionDegrees * (math.pi / AppSizes.s180),
            progress!.value * maxDistance);

        return Positioned(
          right: AppSizes.s4 + offset.dx,
          bottom: 4.0 + offset.dy,
          child: Transform.rotate(
            angle: (1.0 - progress!.value) * math.pi / 2,
            child: child,
          ),
        );
      },
      child: FadeTransition(
        opacity: progress!,
        child: child,
      ),
    );
  }
}
