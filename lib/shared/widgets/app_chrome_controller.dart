import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Snapshot of user interaction state consumed by [AnimatedGradientBackdrop].
@immutable
class BackdropInteractionState {
  final double scrollOffset;
  final double scrollIntensity;
  final int activeBranch;
  final Offset pointerNormalized;

  const BackdropInteractionState({
    this.scrollOffset = 0.0,
    this.scrollIntensity = 0.0,
    this.activeBranch = 0,
    this.pointerNormalized = const Offset(0.5, 0.35),
  });

  BackdropInteractionState copyWith({
    double? scrollOffset,
    double? scrollIntensity,
    int? activeBranch,
    Offset? pointerNormalized,
  }) {
    return BackdropInteractionState(
      scrollOffset: scrollOffset ?? this.scrollOffset,
      scrollIntensity: scrollIntensity ?? this.scrollIntensity,
      activeBranch: activeBranch ?? this.activeBranch,
      pointerNormalized: pointerNormalized ?? this.pointerNormalized,
    );
  }
}

/// Shared lightweight controller for auto-hiding top/bottom glass chrome on
/// scroll and driving scroll/pointer reactivity on [AnimatedGradientBackdrop].
///
/// Uses [ValueNotifier]s so high-frequency scroll/pointer updates only repaint
/// listening chrome and the backdrop without rebuilding screen widget trees.
class AppChromeController {
  AppChromeController._();

  static final AppChromeController instance = AppChromeController._();

  /// Whether the floating top bar and bottom navigation dock are shown.
  final ValueNotifier<bool> chromeVisible = ValueNotifier<bool>(true);

  /// Live scroll & pointer telemetry driving interactive backdrop orbs.
  final ValueNotifier<BackdropInteractionState> backdrop =
      ValueNotifier<BackdropInteractionState>(const BackdropInteractionState());

  double _accumulatedDelta = 0.0;

  void showChrome() {
    _accumulatedDelta = 0.0;
    if (!chromeVisible.value) {
      chromeVisible.value = true;
    }
  }

  void hideChrome() {
    _accumulatedDelta = 0.0;
    if (chromeVisible.value) {
      chromeVisible.value = false;
    }
  }

  void setActiveBranch(int index) {
    showChrome();
    if (backdrop.value.activeBranch != index) {
      backdrop.value = backdrop.value.copyWith(
        activeBranch: index,
        scrollOffset: 0.0,
        scrollIntensity: 0.0,
      );
    }
  }

  void updatePointer(Offset localPosition, Size viewportSize) {
    if (viewportSize.width <= 0 || viewportSize.height <= 0) return;
    final nx = (localPosition.dx / viewportSize.width).clamp(0.05, 0.95);
    final ny = (localPosition.dy / viewportSize.height).clamp(0.05, 0.95);
    final current = backdrop.value.pointerNormalized;
    if ((nx - current.dx).abs() < 0.015 && (ny - current.dy).abs() < 0.015) {
      return;
    }
    backdrop.value = backdrop.value.copyWith(
      pointerNormalized: Offset(nx, ny),
    );
  }

  bool handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    final pixels = notification.metrics.pixels.clamp(0.0, 2400.0);

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0.0;
      if (delta.abs() > 0.5) {
        final intensity = (delta.abs() / 24.0).clamp(0.0, 1.0);
        backdrop.value = backdrop.value.copyWith(
          scrollOffset: pixels,
          scrollIntensity: intensity,
        );
      }

      if (pixels <= 12.0) {
        showChrome();
        return false;
      }

      // Only auto-hide chrome on user-initiated drag scrolls, not programmatic
      // layout/scrollToBottom adjustments or test ensureVisible calls.
      if (notification.dragDetails == null) {
        return false;
      }

      // Accumulate small deltas in one direction to avoid jitter.
      if ((delta > 0 && _accumulatedDelta < 0) ||
          (delta < 0 && _accumulatedDelta > 0)) {
        _accumulatedDelta = 0.0;
      }
      _accumulatedDelta += delta;

      if (_accumulatedDelta > 18.0 && pixels > 48.0) {
        hideChrome();
      } else if (_accumulatedDelta < -14.0) {
        showChrome();
      }
    } else if (notification is ScrollEndNotification) {
      _accumulatedDelta = 0.0;
      if (backdrop.value.scrollIntensity != 0.0) {
        backdrop.value = backdrop.value.copyWith(scrollIntensity: 0.0);
      }
    }

    return false;
  }

  void reset() {
    _accumulatedDelta = 0.0;
    chromeVisible.value = true;
    backdrop.value = const BackdropInteractionState();
  }
}
