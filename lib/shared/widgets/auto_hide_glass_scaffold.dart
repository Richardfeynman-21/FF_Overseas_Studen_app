import 'package:flutter/material.dart';
import '../../core/theme/design_tokens.dart';
import 'app_chrome_controller.dart';

/// Scaffold wrapper that smoothly collapses [appBar] on downward scroll while
/// feeding vertical scroll & touch coordinates to [AppChromeController] so the
/// bottom nav dock auto-hides and [AnimatedGradientBackdrop] reacts live.
class AutoHideGlassScaffold extends StatelessWidget {
  final Widget appBar;
  final Widget body;
  final bool enableAutoHide;
  final bool showStatusBarSpacerWhenHidden;

  const AutoHideGlassScaffold({
    super.key,
    required this.appBar,
    required this.body,
    this.enableAutoHide = true,
    this.showStatusBarSpacerWhenHidden = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isTestBinding =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final duration = (disableAnimations || isTestBinding)
        ? Duration.zero
        : DesignTokens.standardMotion;
    final topInset = MediaQuery.paddingOf(context).top;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => AppChromeController.instance
          .updatePointer(event.position, MediaQuery.sizeOf(context)),
      onPointerMove: (event) => AppChromeController.instance
          .updatePointer(event.position, MediaQuery.sizeOf(context)),
      child: NotificationListener<ScrollNotification>(
        onNotification: enableAutoHide
            ? AppChromeController.instance.handleScrollNotification
            : null,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: AppChromeController.instance.chromeVisible,
                builder: (context, visible, child) {
                  final showTop = !enableAutoHide || visible;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showStatusBarSpacerWhenHidden)
                        AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          height: showTop ? 0.0 : topInset,
                        ),
                      ClipRect(
                        child: AnimatedAlign(
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          alignment: Alignment.bottomCenter,
                          heightFactor: showTop ? 1.0 : 0.0,
                          child: AnimatedSlide(
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            offset: showTop
                                ? Offset.zero
                                : const Offset(0.0, -0.35),
                            child: AnimatedOpacity(
                              duration: duration,
                              opacity: showTop ? 1.0 : 0.0,
                              child: IgnorePointer(
                                ignoring: !showTop,
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                child: appBar,
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
