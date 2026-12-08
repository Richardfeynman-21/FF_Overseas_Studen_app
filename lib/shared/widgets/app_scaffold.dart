import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/design_tokens.dart';
import 'animated_gradient_backdrop.dart';
import 'app_chrome_controller.dart';
import 'floating_glass_nav_bar.dart';

/// AppScaffold serves as the Liquid Glass shell for the main 5-tab navigation.
/// Automatically hides the floating bottom dock on downward scroll or when
/// the software keyboard is open, while feeding scroll & touch coordinates into
/// [AppChromeController] for the interactive backdrop.
class AppScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppScaffold({
    super.key,
    required this.navigationShell,
  });

  void _onDestinationSelected(int index) {
    AppChromeController.instance.setActiveBranch(index);
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final navDuration = (disableAnimations || isTestBinding)
        ? Duration.zero
        : DesignTokens.standardMotion;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => AppChromeController.instance
          .updatePointer(event.position, MediaQuery.sizeOf(context)),
      onPointerMove: (event) => AppChromeController.instance
          .updatePointer(event.position, MediaQuery.sizeOf(context)),
      child: NotificationListener<ScrollNotification>(
        onNotification: AppChromeController.instance.handleScrollNotification,
        child: Scaffold(
          extendBody: true,
          body: AnimatedGradientBackdrop(
            child: navigationShell,
          ),
          bottomNavigationBar: ValueListenableBuilder<bool>(
            valueListenable: AppChromeController.instance.chromeVisible,
            builder: (context, chromeVisible, child) {
              final showNav = chromeVisible && !keyboardOpen;
              return AnimatedSlide(
                duration: navDuration,
                curve: Curves.easeOutCubic,
                offset: showNav ? Offset.zero : const Offset(0.0, 1.35),
                child: AnimatedOpacity(
                  duration: navDuration,
                  opacity: showNav ? 1.0 : 0.0,
                  child: IgnorePointer(
                    ignoring: !showNav,
                    child: child,
                  ),
                ),
              );
            },
            child: FloatingGlassNavBar(
              currentIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
            ),
          ),
        ),
      ),
    );
  }
}

/// Smooth directional cross-fade + subtle slide/scale container for switching
/// between [StatefulShellBranch] navigators while preserving full branch state.
class AnimatedBranchContainer extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  @override
  State<AnimatedBranchContainer> createState() =>
      _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _previousIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      final disableAnimations = MediaQuery.disableAnimationsOf(context);
      final isTestBinding =
          WidgetsBinding.instance.runtimeType.toString().contains('Test');
      if (disableAnimations || isTestBinding) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final goingForward = widget.currentIndex >= _previousIndex;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        final isTransitioning = _controller.isAnimating &&
            _previousIndex != widget.currentIndex;

        return Stack(
          fit: StackFit.expand,
          children: List<Widget>.generate(widget.children.length, (index) {
            final isCurrent = index == widget.currentIndex;
            final isOutgoing = isTransitioning && index == _previousIndex;

            if (!isCurrent && !isOutgoing) {
              return Offstage(
                offstage: true,
                child: widget.children[index],
              );
            }

            if (isOutgoing) {
              final outDx = (goingForward ? -0.025 : 0.025) * t;
              return IgnorePointer(
                child: Opacity(
                  opacity: (1.0 - t).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(
                      MediaQuery.sizeOf(context).width * outDx,
                      0,
                    ),
                    child: widget.children[index],
                  ),
                ),
              );
            }

            // Incoming active branch
            final inDx = (goingForward ? 0.035 : -0.035) * (1.0 - t);
            final scale = 0.985 + (0.015 * t);
            return Opacity(
              opacity: isTransitioning ? t.clamp(0.0, 1.0) : 1.0,
              child: Transform.translate(
                offset: Offset(
                  MediaQuery.sizeOf(context).width * inDx,
                  0,
                ),
                child: Transform.scale(
                  scale: scale,
                  child: widget.children[index],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
